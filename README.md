# transient-containers.el

A lightning-fast, keyboard-driven Emacs package for navigating container filesystems via [TRAMP](https://www.gnu.org/software/tramp/) and [Transient](https://magit.vc/manual/transient/). 

While packages like `docker.el` provide heavy-duty robust Dashboards to manage all your Docker resources, `transient-containers.el` is designed explicitly to skip the dashboard and act as a rapid shortcut to immediately open a file system in `docker`, `podman`, or Apple's native macOS `container` backend.

## Requirements
* Emacs 29.1+ (Relies on the `tramp-container` library introduced in Emacs 29)
* `transient` package (Built-in on Emacs 28+, available on ELPA)
* `docker`, `podman`, or the macOS native `container` CLI installed and available in `$PATH`.

## Installation

### manual (load-path)
1. Clone this repository to a location in your `load-path`.
2. Add the following to your `init.el`:

```elisp
(add-to-list 'load-path "/path/to/transient-containers")
(require 'transient-containers)
;; Bind the dispatch menu to a key of your choice
(global-set-key (kbd "C-c c") 'transient-containers)
```

### use-package & straight.el
```elisp
(use-package transient-containers
  :straight (transient-containers :type git :host github :repo "YOUR_GITHUB/transient-containers")
  :bind ("C-c c" . transient-containers))
```

## Usage
Simply run `M-x transient-containers` (or your bound key). 

This command will immediately ask you to **select a running container** via `completing-read`. Under the hood, the package automatically queries your current backend (Docker, Podman, or macOS Native) for active containers.

Once selected, the Transient popup menu will open, offering actions for that specific container:

* `d`: **Dired** - Jump into `dired` at the container's filesystem root directory (`/`).
* `f`: **Find File** - Drop into `find-file` completion from the container's root.
* `s`: **Shell** - Spawn a TRAMP `*shell*` inside the container immediately.
* `b`: **Toggle Backend** - Switch your backend instantly between `docker`, `podman`, or `macOS native (container)`. Doing this restarts the container selection interface.

## Features
* **Zero Configuration**: Figures out the running containers and maps the correct TRAMP paths instantly.
* **Apple Silicon Support**: Natively registers and routes files through Apple's native macOS `container` virtualization wrapper (`container exec`). 

## License
MIT License.
