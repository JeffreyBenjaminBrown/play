;; -*- lexical-binding: t; -*-
;; Added by Package.el.  This must come before configurations of
;; installed packages.  Don't delete this line.  If you don't want it,
;; just comment it out by adding a semicolon to the start of the line.
;; You may delete these explanatory comments.
(require 'package)
(setq package-install-upgrade-built-in t)
(add-to-list 'package-archives
             '("gnu" . "https://elpa.gnu.org/packages/"))
(package-initialize)
(require 'use-package)
(add-to-list 'load-path "/home/jeff/.emacs.d/elisp/")

(;; Use in conjunction with 'diredt-omit-mode'
 setq dired-omit-files
      (rx (or (seq bol "." eol) ; matches "."
              (seq bol ".." eol) ; matches ".."
              (seq bol "." (+ any) eol)))) ; matches other dotfiles

(;; Workaround for magit 4.5.0 variable rename.
 ;; TODO : At some point in the future this should become unnecessary.
 ;; I'm not sure why I need it right now;
 ;; I'm hoping it's that nixos-unstable just has to catch up.
 with-eval-after-load 'magit-section
  (unless (boundp 'magit-section-visibility-indicator)
    (defvaralias 'magit-section-visibility-indicator
      'magit-section-visibility-indicators)))

(progn
  (defun pad-the-next-dot ()
    "Find the next literal '.'. Insert a space before and after."
    (interactive)
    (when (search-forward "." nil t)
      (backward-char)
      (insert " ")
      (forward-char)
      (insert " ")))
  (global-set-key (kbd "C-c .") 'pad-the-next-dot))

(with-eval-after-load 'shell
  ;; https://github.com/CeleritasCelery/emacs-native-shell-complete
  (native-complete-setup-bash))

;; I probably don't need this but it seems harmless.
(setq tab-stop-list '(2 4 6 8 10 12 14 16 18 20 22 24 26 28 30 32 34 36 38 40 42 44 46 48 5 0 52 54 56 58 60 62 64 66 68 70 72 74 76 78 80 82 84 86 88 90 92 94 96 98 100))

;; to avoid hearing beeps
(setq visible-bell t)

;; Indicate hidden text with " ⬎" instead of an ellipsis.
;; Other likely candidates:
;; ‣ ⁕ ↷ ↝ → ⇀ ⇢ ⇾ ⋱ 〉 ► ▻ ➝ ➛ ⟝ ⟶ ⫎ ⬎ ✳
;; Source; Reddit user xtajv
;;   https://www.reddit.com/r/emacs/comments/8r3x9w/can_i_change_what_chars_folded_text_is_displayed/
(set-display-table-slot standard-display-table
                        'selective-display (string-to-vector " ⬎"))

(add-to-invisibility-spec '(jbb-fold . t))
  ;; Has this effect:
  ;; If the 'invisible property of an overlay is set to 'jbb-fold,
  ;; the "invisible" text will be rendered with "⬎".
  ;; (Search this text for ⬎ to see why it's not an ellipsis, the default.)
  ;; Had I instead written `(add-to-invisibility-spec 'jbb-fold),
  ;; nothing would be shown to indicate the hidden text.
  ;; Details: https://www.gnu.org/software/emacs/manual/html_node/elisp/Managing-Overlays.html

(add-to-list 'auto-mode-alist '("\\.nix\\'" . nix-mode))
(add-to-list 'auto-mode-alist '("Makefile" . makefile-mode))

(global-auto-revert-mode t) ;; reload files when changed

(add-hook 'erlang-mode-hook
	  (lambda ()
	    (setq erlang-indent-level 2)))

(add-hook 'sh-mode-hook
          (lambda ()
            (setq sh-basic-offset 2)
            (setq sh-indentation 2)
            (setq tab-width 2)
            (setq indent-tabs-mode nil)))

;; ;; ;; Other stuff ;; ;; ;;

(setq yas-snippet-dirs
      '( ;; This is a singleton list; it could be longer.
	"/home/jeff/.emacs.d/yasnippets/"))
(add-hook 'org-mode-hook #'yas-minor-mode)
;; (yas-global-mode t)
(global-set-key (kbd "C-c y") 'yas-insert-snippet)

;; Prevent align-regexp from using tabs
;; https://stackoverflow.com/a/25164056/916142
(defadvice align-regexp (around align-regexp-with-spaces activate)
  (let ((indent-tabs-mode nil))
    ad-do-it))

;; So that copy and paste works from Emacs-in-Bash to other apps.
(xclip-mode 1)

(add-hook 'go-mode-hook
          (lambda ()
            (setq tab-width 2)
            (setq indent-tabs-mode nil)))

(setq ess-style 'RStudio)  ;; prevents auto-applying RStudio-style
(add-hook 'ess-r-mode-hook
          (lambda ()
            (setq ess-indent-offset 2)
            (setq tab-width 2)
            (setq indent-tabs-mode nil)))

;; ;; Visual Basic (at .emacs.d/elisp/visual-basic-mode.el)
;; (autoload 'visual-basic-mode "visual-basic-mode" "Visual Basic mode." t)
;; (push '("\\.\\(?:frm\\|\\(?:ba\\|cl\\|vb\\)s\\)\\'" . visual-basic-mode)
;;        auto-mode-alist)

;; PureScript
(require 'psc-ide)
(add-hook 'purescript-mode-hook
  (lambda ()
    (psc-ide-mode)
    (company-mode)
    (flycheck-mode)
    (turn-on-purescript-indentation)))

;; Use spaces instead of tabs for all modes
(setq-default indent-tabs-mode nil)

(progn ;; rust-mode
  ;; (add-to-list 'load-path "~/hodal/skg/_burying/rust-indent/")
  ;; (require 'jbb-rust-indent)
  (setq rust-indent-offset 2)
  (defface jbb-rust-punct-face
    '((t :foreground "#ffff00"))
    "Face for Rust punctuation and brackets (excluding '?').")
  (defun jbb-rust--punct-or-bracket-matcher (limit)
    "Match one punctuation/bracket char (\\s., \\s(, \\s)) except '?' up to LIMIT."
    (let (found)
      (while (and (not found)
                  (re-search-forward
                   "\\(?:\\s.\\|\\s(\\|\\s)\\|[<>]\\)" limit t))
        (let* ((end (point))
               (start (1- end))
               (c (char-before end)))
          (unless (eq c ??)
            (set-match-data (list start end))
            (setq found t))))
      found))
  (defun jbb-rust-punct-setup ()
    (font-lock-add-keywords
     nil
     '((jbb-rust--punct-or-bracket-matcher 0 'jbb-rust-punct-face t))
     'append)
    (font-lock-flush)
    (font-lock-ensure))
  (add-hook 'rust-mode-hook #'jbb-rust-punct-setup))

(use-package typescript-mode
  :mode "\\.ts\\'"
  :config
  (setq typescript-indent-level 2) ; indentation size
  (add-hook 'typescript-mode-hook
            (lambda ()
              (setq indent-tabs-mode nil))))

;; Gleam, a language like Erlang with static types
;; (load-file "/home/jeff/.emacs.d/elisp/gleam-mode/gleam-mode.el")
;; (require 'gleam-mode)
;; (add-to-list 'auto-mode-alist '("\\.gleam$" . gleam-mode))

(advice-add ;; so that M-. called on 'name' looks for name without 's.
 'xref-backend-identifier-at-point :filter-return
 (lambda (id)
   (when (stringp id)
     (string-trim id "['\"]" "['\"]"))))

;; no tabs
(add-hook 'python-mode-hook
          (lambda ()
            (setq-default indent-tabs-mode nil)
            (setq tab-width 2)
            (setq python-indent 2)
            (setq python-indent-offset 2)))

;; mwim
(global-set-key (kbd "C-a") 'mwim-beginning)
(global-set-key (kbd "C-e") 'mwim-end)

;; block-nav
(setq block-nav-center-after-scroll nil)
(setq block-nav-move-skip-shallower nil)
(global-set-key (kbd "M-<down>") 'block-nav-next-block)
(global-set-key (kbd "M-<up>") 'block-nav-previous-block)
(global-set-key (kbd "M-<right>") 'block-nav-next-indentation-level)
(global-set-key (kbd "M-<left>") 'block-nav-previous-indentation-level)

;; iflipb: change buffers fast
(global-set-key (kbd "<C-tab>")         'iflipb-next-buffer)
(global-set-key (kbd "<C-iso-lefttab>") 'iflipb-previous-buffer)

;; Use `ibuffer` (good sorting, other commands) instead of `list-buffers`.
(global-set-key (kbd "C-x C-b") 'ibuffer)

;; neotree: a tree view for something like dired
(setq neo-theme 'ascii) ;; possibilities: classic ascii arrow icons nerd

;; rainbow brackets. Very customized, elsewhere in this file
;; (automatically created text,
;; via `M-x customize-group rainbow-delimiters-faces)
;;
;; To load it automatically in code:
;; (add-hook 'prog-mode-hook #'rainbow-delimiters-mode)

(global-set-key (kbd "C-x x C-b") 'persp-list-buffers)
  ;; Like all persp-mode shortcuts, this starts with `C-x x`.
  ;; Like `list-buffers`, it starts with `C-x` and ends with `C-b`.

(global-set-key (kbd "C-x /") 'goto-last-change)

(ctrlf-mode +1)

(global-set-key (kbd "M-o") 'ace-window)

(beacon-mode) ;; temporarily highlight cursor after scroll

(require 'js)
(eval-after-load 'js
  (setq js-indent-level 2))

(global-set-key (kbd "C-c <backspace>") 'smart-hungry-delete-backward-char)
(global-set-key (kbd "C-c C-d")         'smart-hungry-delete-forward-char)
(require 'org) ;; so that the next line knows what org-mode-map is
(eval-after-load 'org
  (progn
    (setq org-fontify-done-headline nil)
      ;; prevents DONE headings from displaying in a special pink font that makes links invisible
    (define-key org-mode-map (kbd "C-c C-d")
      ;; disable because it conflicts with my assignment for smart-hungry-delete-forward-char
      nil)))

;; (defun jbb-org-open-at-point ()
;;   (interactive) ;; _event is ignored
;;   (if ;; This if-else clause testing the major mode is basically unnecessary,
;;       ;; because `jbb-org-open-at-point`
;;       ;; will only be called via the shortcut defined next,
;;       ;; which is only available from org-mode.
;;       (equal "org-mode" (symbol-name major-mode))
;;       (progn (call-interactively 'org-open-at-point)
;; 	     (delete-other-windows))
;;     (message ("jbb-org-open-at-point does nothing outside of org-mode."))
;; ))

(eval-after-load "dired"
  ;; In dired-mode, this lets you use "F" to open all marked files.
  ;; (Mark them with "m" first, and unmark them with "u",
  ;; or unmark all of them with "U".)
  ;; Source:
  ;;   https://stackoverflow.com/a/1110487/916142
  '(progn
     (define-key dired-mode-map "F" 'my-dired-find-file)
     (defun my-dired-find-file (&optional arg)
       "Open each of the marked files, or the file under the point, or when prefix arg, the next N files "
       (interactive "P")
       (mapc 'find-file (dired-get-marked-files nil arg))
       )))

;; (define-key org-mode-map (kbd "C-c C-o")   'jbb-org-open-at-point)
;; ( define-key ;; TODO : Why does this only work for slow clicks?
;;   org-mode-map [mouse-1] 'jbb-org-open-at-point)

;; volatile highlights: highlight kills, undos, etc.
(volatile-highlights-mode t)
;; TODO The above does not make vhl the default -- I still have to enable it
;; in every new buffer. Also the code below doesn't work --
;; I can evaluate it by hand (after evaluating the above line),
;; but it breaks the autoload process.
;; (vhl/define-extension 'undo-tree 'undo-tree-yank 'undo-tree-move)
;; (vhl/install-extension 'undo-tree)

(setq org-roam-db-location "/home/jeff/org-roam/org-roam.db")
(use-package org-roam
  :ensure t
  :hook (after-init . org-roam-mode)
  :custom (org-roam-directory "/home/jeff/org-roam") )
(setq org-roam-v2-ack t) ;; indicates I migrated

(org-roam-db-autosync-mode)

(defalias 'visit-link-from-diff-and-show-backlinks
  ;; From magit, if the cursor is on a link ID,
  ;; this will visit said link and reveal its backlinks.
   (kmacro "C-r : <return> C-SPC C-s ] <return> C-b M-w M-b M-x o r g - i d - g o <tab> <return> C-y <return> C-c n b") )

;; TODO: A lot of global-set-key commands in this file use the wrong syntax,
;; omitting the # symbol. This way works.
;; (So does the lambda expression way, but it's needlessly verbose.)
(global-set-key (kbd "C-c C-l") #'org-insert-link)
(global-set-key (kbd "C-c n l") #'org-store-link)
(global-set-key (kbd "C-c n f") #'org-roam-node-find)
(global-set-key (kbd "C-c n i") #'org-roam-node-insert) ;; insert a *link*
(global-set-key (kbd "C-c n d") #'org-roam-db-sync) ;; update the db
(global-set-key (kbd "C-c n b") #'org-roam-buffer-toggle) ;; show backlinks

(setq org-roam-capture-templates
      '( ("u" "public" plain "%?"
          :if-new (file+head "public/${slug}.org"
                             "#+title: ${title}\n")
          :unnarrowed t)
	 ("i" "personal-ish" plain "%?"
          :if-new (file+head "personal-ish/${slug}.org"
                             "#+title: ${title}\n")
          :unnarrowed t)
	 ("m" "personal-most" plain "%?"
          :if-new (file+head "personal-most/${slug}.org"
                             "#+title: ${title}\n")
          :unnarrowed t)
	 ("p" "personal-proc" plain "%?"
          :if-new (file+head "personal-proc/${slug}.org"
                             "#+title: ${title}\n")
          :unnarrowed t)
	 ("C" "by-claude" plain "%?"
          :if-new (file+head "claude/${slug}.org"
                             "#+title: ${title}\njeff-made: true\n")
          :unnarrowed t)
	 ("d" "deciduous" plain "%?"
          :if-new (file+head "deciduous/${slug}.org"
                             "#+title: ${title}\n")
          :unnarrowed t)
	 ("M" "mincit" plain "%?"
          :if-new (file+head "mincit/${slug}.org"
                             "#+title: ${title}\n")
          :unnarrowed t)
	 ("f" "ofiscal" plain "%?"
          :if-new (file+head "ofiscal/${slug}.org"
                             "#+title: ${title}\n")
          :unnarrowed t)
	 ( ;; DEPRECATED, but indexing requires a passage like this.
          "r" "personal" plain "%?"
          :if-new (file+head "personal/${slug}.org"
                             "#+title: ${title}\n")
          :unnarrowed t)
	 ))

(progn
  (defun jbb-warn-if-personal ()
    (when (and buffer-file-name
               (string-prefix-p
                (file-truename "/home/jeff/org-roam/personal/")
                (file-truename buffer-file-name)))
      ;; (message "File from personal/. Consider recategorizing.")
      (read-key "File from personal/. Consider recategorizing. (press any key)")))
  (add-hook 'find-file-hook #'jbb-warn-if-personal))

;; makes debugging easier. josh suggests
(add-hook 'after-init-hook '(lambda () (setq debug-on-error t)))

;; kill-region should have no effect if the region is not active
  (defvar mark-even-if-inactive nil)

;; ;; Semantic Synchrony
;;   ;; where is the server?
;;     ;; (defvar smsn-server-host "fortytwo.net") ;; online
;;   (defvar smsn-server-host "127.0.0.1") ;; local
;;   (defvar smsn-server-port 8183) ;; 8182 is default
;;   (defvar smsn-server-protocol "websocket") ;; websocket is default
;;   (defvar smsn-default-vcs-file "/mnt/smsn-data/vcs") ;; ought to be default
;;   ;; (defvar smsn-default-freeplane-file "/mnt/smsn-data/it.mm") ;; ought to be default
;;   (let ((default-directory "/home/jeff/.emacs.d/elisp/")) ;; Weird scope!
;;     (normal-top-level-add-subdirs-to-load-path))
;;   (require 'smsn-mode)

(custom-set-variables
 ;; custom-set-variables was added by Custom.
 ;; If you edit it by hand, you could mess it up, so be careful.
 ;; Your init file should contain only one such instance.
 ;; If there is more than one, they won't work right.
 '(custom-safe-themes
   '("cf7ed2618df675fdd07e64d5c84b32031ec97a8f84bfd7cc997938ad8fa0799f" default))
 '(iflipb-ignore-buffers '("()")) ;; ignores no buffers
 '(org-cycle-hide-block-startup t)
 '(org-edit-src-content-indentation 0)
 '(org-fontify-done-headline nil)
 '(org-roam-db-autosync-mode t)
 '(org-src-window-setup 'current-window) ;; This way `C-c '` (org-edit-special) in org-mode on a code block opens the code-edit window full-screen rather than splitting the frame.
 '(org-startup-folded t)
 '(org-todo-keywords '((sequence "TODO" "ONGOING" "AWAITS" "DONE")))
 '(package-archives
   '(("gnu" . "http://elpa.gnu.org/packages/")
     ("melpa" . "http://melpa.org/packages/")
     ("melpa-stable" . "http://stable.melpa.org/packages/")))
 '(package-selected-packages
   '(erlang org-roam undo-tree scala-mode python-mode org nix-mode markdown-mode magit intero hide-lines csv-mode auctex))
 '(safe-local-variable-values
   '((org-src-preserve-indentation)
     (eval require 'ox-texinfo+ nil t)
     (eval require 'ol-info)))
 '(warning-suppress-log-types '(((unlock-file))))
 '(yas-wrap-around-region t))

;; word wrap when starting org-mode
(add-hook 'org-mode-hook 'toggle-truncate-lines)

;; custom, jbb
  (show-paren-mode 1)
  (tool-bar-mode -1) ;; hide some icons I never use
  ;; fonts, colors
    (add-to-list 'default-frame-alist '(background-color . "#eeeeee"))
    (set-face-attribute 'region nil :background "#ccc")
    (load-theme 'manoj-dark)

(set-face-attribute ;; Make lines starting with #+ in org files 1/3 height.
 'org-meta-line nil :height 0.33)

(custom-set-faces
 ;; custom-set-faces was added by Custom.
 ;; If you edit it by hand, you could mess it up, so be careful.
 ;; Your init file should contain only one such instance.
 ;; If there is more than one, they won't work right.
 '(default ((t (:family "DejaVu Sans Mono" :foundry "PfEd" :slant normal :weight normal :height 250 :width normal)))) ;; jbb height
 '(ctrlf-highlight-active ((t (:inherit isearch :background "#00ff55" :distant-foreground "#550000" :foreground "#990000"))))
 '(org-level-1 ((t (:extend nil :foreground "#ff8888"))))
   ;; pink rather than red, which is dark
 '(org-level-10 ((t (:foreground "orange"))))
 '(org-level-11 ((t (:foreground "yellow"))))
 '(org-level-12 ((t (:foreground "green"))))
 '(org-level-13 ((t (:foreground "cyan"))))
 '(org-level-14 ((t (:foreground "blue"))))
 '(org-level-15 ((t (:foreground "purple"))))
 '(org-level-16 ((t (:foreground "red"))))
 '(org-level-2 ((t (:foreground "orange"))))
 '(org-level-3 ((t (:foreground "yellow"))))
 '(org-level-4 ((t (:foreground "green"))))
 '(org-level-5 ((t (:foreground "cyan"))))
 '(org-level-6 ((t (:foreground "blue"))))
 '(org-level-7 ((t (:foreground "purple"))))
 '(org-level-8 ((t (:foreground "red"))))
 '(org-level-9 ((t (:foreground "red"))))
 '(rainbow-delimiters-base-error-face ((t (:inherit rainbow-delimiters-base-face :background "Red" :foreground "White"))))
 '(rainbow-delimiters-depth-1-face ((t (:inherit rainbow-delimiters-base-face :background "Black" :foreground "White"))))
 '(rainbow-delimiters-depth-2-face ((t (:inherit rainbow-delimiters-base-face :background "white" :foreground "black"))))
 '(rainbow-delimiters-depth-3-face ((t (:inherit rainbow-delimiters-base-face :background "#000066" :foreground "White"))))
 '(rainbow-delimiters-depth-4-face ((t (:inherit rainbow-delimiters-base-face :background "#9999ff" :foreground "black"))))
 '(rainbow-delimiters-depth-5-face ((t (:inherit rainbow-delimiters-base-face :background "#003300" :foreground "white"))))
 '(rainbow-delimiters-depth-6-face ((t (:inherit rainbow-delimiters-base-face :background "#77ff77" :foreground "black"))))
 '(rainbow-delimiters-depth-7-face ((t (:inherit rainbow-delimiters-base-face :background "#884400" :foreground "white"))))
 '(rainbow-delimiters-depth-8-face ((t (:inherit rainbow-delimiters-base-face :background "#ffff66" :foreground "black"))))
 '(rainbow-delimiters-depth-9-face ((t (:inherit rainbow-delimiters-base-face :background "#550055" :foreground "#ffff33")))))

(put 'narrow-to-region 'disabled nil)
(put 'downcase-region 'disabled nil)
(put 'upcase-region 'disabled nil)
(put 'scroll-left 'disabled nil)

;;(add-to-list 'load-path "/usr/local/mercury-14.01.1/lib/mercury/elisp")
;;(autoload 'mdb "gud" "Invoke the Mercury debugger" t)

;; Intero, the Haskell IDE: http://chrisdone.github.io/intero/
;; (add-hook 'haskell-mode-hook 'intero-mode)

;; elpy, the emacs python environment
;;(setq elpy-rpc-python-command "python3")
;;(elpy-enable)

;; exec-path-from-shell, which package makes Emacs's PATH match shell's
;;(when (memq window-system '(mac ns x))
;;  (exec-path-from-shell-initialize))

;; plucked from https://gitlab.haskell.org/ghc/ghc/-/wikis/emacs
(add-hook 'before-save-hook 'delete-trailing-whitespace)
(setq kill-whole-line t) ;; cursor at start => C-k kills the newline too
(column-number-mode 1)
(setq-default fill-column 80) ;; reformat a comment with M-q

(menu-bar-mode -1) ;; Whether to show it. (t for true, -1 for nil.)

(load-file "~/.emacs.d/functions.el")

(setq org-id-link-to-org-use-id 't)
;; C-c n l = org-store-link
;; nil didn't seem to work.
;; t gives me properties when I run org-store-link.
;; 'use-existing creates no properties drawers when I need
;; -- when running `C-c n l` (org-store-link)
  ;; controls creation of properties drawers under org-roam nodes

(global-unset-key [M-wheel-up])
(global-unset-key [M-wheel-down])

(setq ;; Emacs defaults tags-case-fold-search to default, which inherits case-fold-search=t, which causes it toignore case in TAGS files. This changes that.
 tags-case-fold-search nil)
;; haskell-mode's interactive-haskell-mode binds M-. to a command that,
;; with no GHCi session, writes a TAGS file beside the buffer (via
;; hasktags) and swaps it in, prompting "Keep current list of tags
;; tables also?". Use plain xref, with the project's TAGS, instead.
(with-eval-after-load 'haskell
  (define-key interactive-haskell-mode-map (kbd "M-.") nil))
