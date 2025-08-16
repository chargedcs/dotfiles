; MINIMAL
(setq inhibit-startup-message t)

(scroll-bar-mode -1)        ; Disable visible scrollbar
(tool-bar-mode -1)          ; Disable the toolbar
(tooltip-mode -1)           ; Disable tooltips
(set-fringe-mode 10)        ; Give some breathing room

(menu-bar-mode -1)            ; Disable the menu bar

;; Set up the visible bell
(setq visible-bell t)

(defun my/setup-emacs-ui (frame)
  (with-selected-frame frame
    (set-face-attribute 'default nil :font "JetBrains Mono Nerd Font" :height 120)
    (set-face-attribute 'variable-pitch nil :font "Ubuntu" :height 120 :weight 'regular)
    (set-face-attribute 'fixed-pitch nil :font "JetBrains Mono Nerd Font" :height 120)

    (load-theme 'doom-tokyo-night t)

    (doom-modeline-mode 1)

    (with-eval-after-load 'org
      (set-face-attribute 'org-block nil    :foreground nil :inherit 'fixed-pitch)
      (set-face-attribute 'org-table nil    :inherit 'fixed-pitch)
      (set-face-attribute 'org-formula nil  :inherit 'fixed-pitch)
      (set-face-attribute 'org-code nil     :inherit '(shadow fixed-pitch))
      (set-face-attribute 'org-verbatim nil :inherit '(shadow fixed-pitch))
      (set-face-attribute 'org-special-keyword nil :inherit '(font-lock-comment-face fixed-pitch))
      (set-face-attribute 'org-meta-line nil :inherit '(font-lock-comment-face fixed-pitch))
      (set-face-attribute 'org-checkbox nil  :inherit 'fixed-pitch))))

(my/setup-emacs-ui (selected-frame))

(add-hook 'after-make-frame-functions #'my/setup-emacs-ui)

(unless (display-graphic-p)
  (xterm-mouse-mode 1)
  (global-set-key [mouse-1] 'mouse-set-point))

;; PKG MANAGER
(require 'package)

(setq package-archives '(("melpa" . "https://melpa.org/packages/")
                         ("org" . "https://orgmode.org/elpa/")
                         ("elpa" . "https://elpa.gnu.org/packages/")))

(package-initialize)
(unless package-archive-contents
 (package-refresh-contents))

;; Initialize use-package on non-Linux platforms
(unless (package-installed-p 'use-package)
   (package-install 'use-package))

(require 'use-package)
(setq use-package-always-ensure t) ; MAKE SURE PKGS R INSTALLED

;; IVY
(use-package ivy
  :diminish
  :config
  (ivy-mode)
  )
(use-package counsel
  :bind (("M-x" . counsel-M-x)
	 ("C-x C-f" . counsel-find-file)))

(use-package find-file-in-project)

(use-package ivy-rich
  :diminish
  :init
  (ivy-rich-mode 1)
  )

(use-package doom-themes)
(load-theme 'doom-tokyo-night t)

(column-number-mode)
(global-display-line-numbers-mode t)

(dolist (mode '(org-mode-hook
		term-shell-hook
		eshell-mode-hook))
  (add-hook mode (lambda () (display-line-numbers-mode 0))))

(use-package rainbow-delimiters
  :hook (prog-mode . rainbow-delimiters-mode))

(custom-set-variables
 ;; custom-set-variables was added by Custom.
 ;; If you edit it by hand, you could mess it up, so be careful.
 ;; Your init file should contain only one such instance.
 ;; If there is more than one, they won't work right.
 '(package-selected-packages
   '(beacon c-mode counsel dashboard doom-modeline doom-themes evil
	    find-file-in-project general good-scroll ivy-rich lua-mode
	    markdown-mode neotree org-bullets python-mode
	    rainbow-delimiters toc-org vterm)))
(custom-set-faces
 ;; custom-set-faces was added by Custom.
 ;; If you edit it by hand, you could mess it up, so be careful.
 ;; Your init file should contain only one such instance.
 ;; If there is more than one, they won't work right.
 )

(which-key-mode) ;; NOW BUILT INTO EMACS!

;; ESC to get tf out
(global-set-key (kbd "<escape>") 'keyboard-escape-quit) 

(use-package general
  :config
  (general-evil-setup t))
(nvmap :keymaps 'override :prefix "SPC"
       "h r r" '((lambda () (interactive) (load-file "~/.config/emacs/init.el")) :which-key "Reload emacs config")
       "l t"   '(load-theme :which-key "Load theme")
       "t t"   '(toggle-truncate-lines :which-key "Toggle truncate lines")
       "b k"   '(kill-current-buffer :which-key "Kill the current buffer.")
       "b i"   '(ibuffer :which-key "Open iBuffer")
       "o T"   '(vterm :which-key "Open vterm")
       "."     '(find-file :which-key "Find file")
       "o t"   '(org-babel-tangle :which-key "Org babel tangle")
       "o a"   '(org-agenda :which-key "Org agenda")
       "s r"   '(split-window-right :which-key "Split Window Right"))

(use-package evil
  :config
  (evil-mode 1))

(blink-cursor-mode 0)

(use-package beacon)
(beacon-mode 1)

;; Org bullets
(use-package org-bullets
  :hook (org-mode . org-bullets-mode)
  :custom
  (org-bullets-bullet-list '("◉" "○" "●" "○" "●" "○" "●")))

(use-package toc-org
  :commands toc-org-enable
  :init (add-hook 'org-mode-hook 'toc-org-enable))

(toc-org-mode 1)

(custom-set-faces
  '(org-level-1 ((t (:inherit outline-1 :height 1.5))))
  '(org-level-2 ((t (:inherit outline-2 :height 1.4))))
  '(org-level-3 ((t (:inherit outline-3 :height 1.3))))
  '(org-level-4 ((t (:inherit outline-4 :height 1.25))))
  '(org-level-5 ((t (:inherit outline-5 :height 1.2))))
)

(dolist (ah '(org-mode-hook))
  (add-hook ah (lambda () (variable-pitch-mode 1))))

;; Close stuff
(electric-pair-mode 1)

(use-package vterm)

(use-package python-mode)
(use-package lua-mode)
(use-package markdown-mode)

(use-package dashboard
  :init      
  (setq dashboard-banner-logo-title "Charged's Emacs")
  (setq dashboard-startup-banner 'logo)
  (setq dashboard-center-content t)
  (setq dashboard-items '((recents . 5)))
  :config
  (dashboard-setup-startup-hook)
  (dashboard-modify-heading-icons '((recents . "file-text"))))

(setq initial-buffer-choice (lambda () (get-buffer "*dashboard*")))

(use-package neotree)

(if (boundp 'comp-deferred-compilation)
    (setq comp-deferred-compilation nil)
    (setq native-comp-deferred-compilation nil))
