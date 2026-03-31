;;; transient-containers.el --- Fast transient UI to open files in containers -*- lexical-binding: t; -*-

;; Copyright (C) 2026 Ariel Serranoni

;; Author: Ariel Serranoni
;; Version: 0.1.0
;; Package-Requires: ((emacs "29.1") (transient "0.4.0"))
;; Keywords: convenience, tools, docker, containers

;;; Commentary:
;; This package provides a fast, keyboard-driven Transient menu to
;; access the filesystem of local Docker and Podman containers via TRAMP.
;; It utilizes the built-in `tramp-container` library provided in Emacs 29+.

;;; Code:

(require 'transient)
(require 'tramp)

(defgroup transient-containers nil
  "Transient menu for quick container filesystem access."
  :group 'tools)

(defcustom transient-containers-backend 'docker
  "The container backend to use.
Either `docker', `podman', or `container' (Apple native)."
  :type '(choice (const :tag "Docker" docker)
          (const :tag "Podman" podman)
          (const :tag "macOS native" container)))

;; Register the native macOS 'container' CLI with TRAMP
(with-eval-after-load 'tramp
  (unless (assoc "container" tramp-methods)
    (add-to-list 'tramp-methods
                 '("container"
                   (tramp-login-program "container")
                   ;; We omit -u %u here as `container exec` might not support username switching yet
                   (tramp-login-args (("exec") ("-it") ("%h") ("/bin/sh")))
                   (tramp-remote-shell "/bin/sh")
                   (tramp-remote-shell-login ("-l"))
                   (tramp-remote-shell-args ("-i" "-c"))))))

(defvar transient-containers--current-container nil
  "Internal variable to store the selected container.")

(defun transient-containers--get-backend-string ()
  "Return backend as a string."
  (symbol-name transient-containers-backend))

(defun transient-containers--list-active ()
  "Return a list of active container names."
  (let* ((backend (transient-containers--get-backend-string))
         (cmd (if (string= backend "container")
                  "container ls -q"
                (format "%s ps --format '{{.Names}}'" backend)))
         (output (shell-command-to-string cmd)))
    (split-string (string-trim output) "\n" t)))

(defun transient-containers--select-container ()
  "Prompt the user to select an active container."
  (let* ((containers (transient-containers--list-active)))
    (unless containers
      (user-error "No active containers found using %s" transient-containers-backend))
    (completing-read "Container: " containers nil t)))

(defun transient-containers--tramp-path (container &optional path)
  "Return the TRAMP path for CONTAINER. Optionally append PATH."
  (let ((cmd (transient-containers--get-backend-string)))
    (format "/%s:%s:%s" cmd container (or path "/"))))

;;;###autoload (autoload 'transient-containers-dired "transient-containers" nil t)
(transient-define-suffix transient-containers-dired ()
  "Open Dired in the selected container."
  (interactive)
  (let ((path (transient-containers--tramp-path transient-containers--current-container)))
    (dired path)))

;;;###autoload (autoload 'transient-containers-find-file "transient-containers" nil t)
(transient-define-suffix transient-containers-find-file ()
  "Find file in the selected container."
  (interactive)
  (let ((path (transient-containers--tramp-path transient-containers--current-container)))
    (let ((default-directory path))
      (call-interactively 'find-file))))

;;;###autoload (autoload 'transient-containers-shell "transient-containers" nil t)
(transient-define-suffix transient-containers-shell ()
  "Open a shell in the selected container."
  (interactive)
  (let ((path (transient-containers--tramp-path transient-containers--current-container)))
    (let ((default-directory path))
      (shell (format "*shell: %s*" transient-containers--current-container)))))

(transient-define-suffix transient-containers-toggle-backend ()
  "Toggle between docker, podman, and macOS container backend."
  (interactive)
  (setq transient-containers-backend
        (pcase transient-containers-backend
          ('docker 'podman)
          ('podman 'container)
          ('container 'docker)
          (_ 'docker)))
  (message "Transient containers backend set to %s" transient-containers-backend)
  (transient-containers))

(transient-define-prefix transient-containers--menu ()
  "Transient menu for container TRAMP access."
  [:description (lambda () (format "Actions for container: %s" transient-containers--current-container))
   "Actions"
   ("d" "Dired" transient-containers-dired)
   ("f" "Find File" transient-containers-find-file)
   ("s" "Shell" transient-containers-shell)]
  ["Settings"
   ("b" "Toggle Backend (Docker/Podman/macOS)" transient-containers-toggle-backend)])

;;;###autoload
(defun transient-containers ()
  "Select a container and open the action menu."
  (interactive)
  (setq transient-containers--current-container (transient-containers--select-container))
  (transient-containers--menu))

(provide 'transient-containers)
;;; transient-containers.el ends here
