;;; -*- lexical-binding: t; -*-
(require 'package)
(add-to-list 'package-archives '("melpa" . "https://melpa.org/packages/") t)
(package-initialize)
(unless package-archive-contents
  (package-refresh-contents))
(dolist (pkg '(evil key-chord vertico consult base16-theme dired-sidebar))
  (unless (package-installed-p pkg)
    (package-install pkg)))

(setq evil-want-C-u-scroll t
      evil-search-module 'evil-search
      evil-undo-system 'undo-redo
      key-chord-one-key-delay 0.4
      inhibit-startup-screen t
      frame-title-format '("EMACS: %b")
      display-line-numbers-type 'relative
      scroll-margin 10
      scroll-conservatively 101
      mouse-autoselect-window t
      custom-file (locate-user-emacs-file "custom.el"))
(add-hook 'window-setup-hook #'toggle-frame-fullscreen)
(setq-default evil-shift-width 2
              tab-width 2
              indent-tabs-mode nil)

(require 'evil)
(require 'key-chord)

(load custom-file :no-error-if-missing)
(load-theme 'base16-everforest-light-soft t)
(set-face-background 'cursor "black")

(global-display-line-numbers-mode 1)
(global-hl-line-mode 1)
(global-visual-line-mode 1)
(show-paren-mode 1)
(recentf-mode 1)
(tab-bar-mode 1)
(vertico-mode 1)
(xterm-mouse-mode 1)
(key-chord-mode 1)

(evil-mode 1)
(evil-set-leader 'normal (kbd "SPC"))
(key-chord-define evil-insert-state-map "jj" 'evil-normal-state)

(defun my/new-buffer ()
  (interactive)
  (switch-to-buffer (generate-new-buffer "untitled")))

(defun my/edit-file ()
  (interactive)
  (let ((file (read-file-name "Edit file: ")))
    (if (string= file "")
        (my/new-buffer)
      (find-file file))))

(defun my/copy-absolute-path ()
  (interactive)
  (kill-new (or buffer-file-name default-directory)))

(defun my/copy-relative-path ()
  (interactive)
  (kill-new (abbreviate-file-name (or buffer-file-name default-directory))))

(defun my/split-file (below)
  (let ((file (read-file-name "Split file: ")))
    (if below
        (split-window-below)
      (split-window-right))
    (other-window 1)
    (if (string= file "")
        (my/new-buffer)
      (find-file file))))

(defun my/split-file-below ()
  (interactive)
  (my/split-file t))

(defun my/split-file-right ()
  (interactive)
  (my/split-file nil))

(defun my/split-below ()
  (interactive)
  (split-window-below)
  (other-window 1))

(defun my/split-right ()
  (interactive)
  (split-window-right)
  (other-window 1))

(defun my/close ()
  (interactive)
  (if (> (count-windows) 1)
      (delete-window)
    (kill-current-buffer)))

(defvar my/zoom-configuration nil)

(defun my/zoom ()
  (interactive)
  (if my/zoom-configuration
      (progn
        (set-window-configuration my/zoom-configuration)
        (setq my/zoom-configuration nil))
    (setq my/zoom-configuration (current-window-configuration))
    (delete-other-windows)))

(defun my/swap-windows (direction)
  (let ((other (windmove-find-other-window direction)))
    (when (and (window-live-p other)
               (not (eq other (selected-window))))
      (window-swap-states nil other))))

(defun my/swap-left ()
  (interactive)
  (my/swap-windows 'left))

(defun my/swap-down ()
  (interactive)
  (my/swap-windows 'down))

(defun my/swap-up ()
  (interactive)
  (my/swap-windows 'up))

(defun my/swap-right ()
  (interactive)
  (my/swap-windows 'right))

(defun my/resize (direction)
  (pcase direction
    ('left (shrink-window 2 t))
    ('right (enlarge-window 2 t))
    ('down (enlarge-window 2))
    ('up (shrink-window 2))))

(defun my/resize-left ()
  (interactive)
  (my/resize 'left))

(defun my/resize-down ()
  (interactive)
  (my/resize 'down))

(defun my/resize-up ()
  (interactive)
  (my/resize 'up))

(defun my/resize-right ()
  (interactive)
  (my/resize 'right))

(defun my/new-tab ()
  (interactive)
  (let ((file (read-file-name "New tab file: ")))
    (tab-new)
    (if (string= file "")
        (my/new-buffer)
      (find-file file))))

(defun my/nohighlight ()
  (interactive)
  (evil-ex-nohighlight)
  (redisplay t))

(defvar my/dark-theme nil)

(defun my/toggle-theme ()
  (interactive)
  (setq my/dark-theme (not my/dark-theme))
  (mapc #'disable-theme custom-enabled-themes)
  (if my/dark-theme
      (progn
        (load-theme 'base16-everforest-dark-soft t)
        (set-face-background 'cursor "#d3c6a8"))
    (load-theme 'base16-everforest-light-soft t)
    (set-face-background 'cursor "black")))

(defun my/find-git-files ()
  (interactive)
  (let ((default-directory (or (vc-root-dir) default-directory)))
    (consult-fd)))

(defun my/find-config-files ()
  (interactive)
  (let ((default-directory user-emacs-directory))
    (consult-fd)))

(evil-define-key 'normal 'global
  (kbd "<leader>w") 'save-buffer
  (kbd "<leader>z") 'save-buffers-kill-terminal
  (kbd "<leader>ee") 'my/edit-file
  (kbd "<leader>en") 'my/new-buffer
  (kbd "<leader>bd") 'kill-current-buffer
  (kbd "<leader>bl") 'evil-switch-to-windows-last-buffer
  (kbd "<leader>bc") 'my/copy-relative-path
  (kbd "<leader>bC") 'my/copy-absolute-path
  (kbd "[b") 'previous-buffer
  (kbd "]b") 'next-buffer
  (kbd "H") 'previous-buffer
  (kbd "L") 'next-buffer
  (kbd "[ <tab>") 'tab-previous
  (kbd "] <tab>") 'tab-next
  (kbd "[ TAB") 'tab-previous
  (kbd "] TAB") 'tab-next
  (kbd "<leader><tab>d") 'tab-close
  (kbd "<leader>TAB d") 'tab-close
  (kbd "<leader><tab><tab>") 'my/new-tab
  (kbd "<leader>TAB TAB") 'my/new-tab
  (kbd "<leader>V") 'my/split-file-below
  (kbd "<leader>v") 'my/split-file-right
  (kbd "<leader>-") 'my/split-below
  (kbd "<leader>|") 'my/split-right
  (kbd "<leader>q") 'my/close
  (kbd "C-h") 'windmove-left
  (kbd "C-j") 'windmove-down
  (kbd "C-k") 'windmove-up
  (kbd "C-l") 'windmove-right
  (kbd "M-h") 'my/resize-left
  (kbd "M-j") 'my/resize-down
  (kbd "M-k") 'my/resize-up
  (kbd "M-l") 'my/resize-right
  (kbd "C-S-h") 'my/swap-left
  (kbd "C-S-j") 'my/swap-down
  (kbd "C-S-k") 'my/swap-up
  (kbd "C-S-l") 'my/swap-right
  (kbd "C-S-z") 'my/zoom
  (kbd "<leader>ur") 'my/nohighlight
  (kbd "<leader>uc") 'my/toggle-theme
  (kbd "<leader>uC") 'consult-theme
  (kbd "<leader>SPC") 'consult-fd
  (kbd "<leader>ff") 'consult-fd
  (kbd "<leader>fg") 'my/find-git-files
  (kbd "<leader>fc") 'my/find-config-files
  (kbd "<leader>fr") 'consult-recent-file
  (kbd "<leader>fb") 'consult-buffer
  (kbd "<leader>,") 'consult-buffer
  (kbd "<leader>/") 'consult-ripgrep
  (kbd "C-e") 'dired-sidebar-toggle-sidebar
  (kbd "<leader>:") 'consult-complex-command)

(evil-define-key 'insert 'global
  (kbd "C-e") 'dired-sidebar-toggle-sidebar)
