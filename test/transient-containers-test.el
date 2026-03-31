;;; transient-containers-test.el --- Tests for transient-containers -*- lexical-binding: t; -*-

;; Require the test framework
(require 'ert)

;; Load the package to be tested
(require 'transient-containers)
(require 'tramp)

;;; Tests:

(ert-deftest transient-containers-test-get-backend-string ()
  "Test backend string retrieval."
  (let ((transient-containers-backend 'docker))
    (should (string= (transient-containers--get-backend-string) "docker")))
  (let ((transient-containers-backend 'podman))
    (should (string= (transient-containers--get-backend-string) "podman")))
  (let ((transient-containers-backend 'container))
    (should (string= (transient-containers--get-backend-string) "container"))))

(ert-deftest transient-containers-test-tramp-path-docker ()
  "Test parsing docker tramp path."
  (let ((transient-containers-backend 'docker))
    (should (string= (transient-containers--tramp-path "my-container") "/docker:my-container:/"))
    (should (string= (transient-containers--tramp-path "my-container" "/etc/hosts") "/docker:my-container:/etc/hosts"))))

(ert-deftest transient-containers-test-tramp-path-podman ()
  "Test parsing podman tramp path."
  (let ((transient-containers-backend 'podman))
    (should (string= (transient-containers--tramp-path "my-container") "/podman:my-container:/"))
    (should (string= (transient-containers--tramp-path "my-container" "/etc/hosts") "/podman:my-container:/etc/hosts"))))

(ert-deftest transient-containers-test-tramp-path-container ()
  "Test parsing macos container tramp path."
  (let ((transient-containers-backend 'container))
    (should (string= (transient-containers--tramp-path "my-container") "/container:my-container:/"))
    (should (string= (transient-containers--tramp-path "my-container" "/etc/hosts") "/container:my-container:/etc/hosts"))))

(ert-deftest transient-containers-test-tramp-method-registration ()
  "Ensure the 'container' method is actually configured in tramp-methods."
  (should (assoc "container" tramp-methods)))

;; Run parsing test where we stub `shell-command-to-string` 
;; so we don't depend on actual Docker command running during CI.
(ert-deftest transient-containers-test-list-active ()
  "Test active container listing by mocking the shell-command-to-string."
  (cl-letf (((symbol-function 'shell-command-to-string)
             (lambda (cmd)
               ;; Mock response depending on the command executed
               (cond ((string= cmd "docker ps --format '{{.Names}}'") "container1\ncontainer2\n")
                     ((string= cmd "container ls -q") "macos-app\nmacos-dev\n")
                     (t "")))))
    ;; Using docker
    (let ((transient-containers-backend 'docker))
      (let ((res (transient-containers--list-active)))
        (should (= (length res) 2))
        (should (string= (car res) "container1"))
        (should (string= (cadr res) "container2"))))
    
    ;; Using macOS container
    (let ((transient-containers-backend 'container))
      (let ((res (transient-containers--list-active)))
        (should (= (length res) 2))
        (should (string= (car res) "macos-app"))
        (should (string= (cadr res) "macos-dev"))))))

(provide 'transient-containers-test)
;;; transient-containers-test.el ends here
