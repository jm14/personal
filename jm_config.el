;; -*- lexical-binding: t; -*-
(load-theme 'modus-vivendi t)

;; (with-eval-after-load 'python
;;   (setq python-shell-interpreter "ipython"
;;         python-shell-interpreter-args "-i --simple-prompt --colors=NoColor --pprint")
;;   ;; Reclaim C-c C-f for sending the function definition to the REPL
;;   (define-key python-mode-map (kbd "C-c C-f") 'python-shell-send-defun))

(use-package python
  :defer t
  :custom
  (python-shell-interpreter "ipython")
  (python-shell-interpreter-args "-i --simple-prompt --colors=NoColor --pprint")
  :bind
  (:map python-mode-map
        ("C-c C-f" . python-shell-send-defun)))

;; Ensure perspective is installed
;; Ensure both required packages are downloaded and installed
;;(prelude-require-package 'perspective)

(use-package perspective
  :ensure t
  :custom
  ;; Set perspective prefix
  (persp-mode-prefix-key (kbd "C-c M-p"))
  :init
  (persp-mode 1) ; This starts the original perspective minor mode
  :config
  ;; The original perspective package will now start perfectly clean
  ;; and won't remember your buffers from the previous session.
  )

;; Rejig smartparen on mac
(with-eval-after-load 'smartparens
  ;; Slurp & Barf (Arrow direction = where the paren moves)
  (define-key smartparens-mode-map (kbd "s-<right>")   'sp-forward-slurp-sexp)  ;; ⌘ → (push right paren out)
  (define-key smartparens-mode-map (kbd "s-<left>")    'sp-forward-barf-sexp)   ;; ⌘ ← (pull right paren in)
  (define-key smartparens-mode-map (kbd "s-S-<left>")  'sp-backward-slurp-sexp) ;; ⌘ Shift ← (push left paren out)
  (define-key smartparens-mode-map (kbd "s-S-<right>") 'sp-backward-barf-sexp)  ;; ⌘ Shift → (pull left paren in)

  ;; Core Structure (Mnemonic letters with ⌘)
  (define-key smartparens-mode-map (kbd "s-r") 'sp-raise-sexp)     ;; ⌘ r = Raise
  (define-key smartparens-mode-map (kbd "s-u") 'sp-splice-sexp)    ;; ⌘ u = Unwrap
  (define-key smartparens-mode-map (kbd "s-t") 'sp-transpose-sexp) ;; ⌘ t = Transpose (swap)
  (define-key smartparens-mode-map (kbd "s-w") 'sp-wrap-round))    ;; ⌘ w = Wrap in ()



;;(with-eval-after-load 'whitespace
;;  (setq whitespace-style (delq 'lines-tail whitespace-style))
;;  (setq whitespace-style (delq 'lines whitespace-style)))
;;
(use-package whitespace
  :config
  (setq whitespace-style (delq 'lines-tail whitespace-style))
  (setq whitespace-style (delq 'lines whitespace-style)))

;; fun and games
;;(with-eval-after-load 'zone
;;  (setq zone-programs [zone-pgm-drip])) ; always run the matrix style char drop
;;(zone-when-idle 300) ; 300 seconds

(use-package zone
  :functions zone-when-idle
  :config
  (setq zone-programs [zone-pgm-drip])
  (zone-when-idle 300)) ; 5 minutes

;; Dirvish is a nice directory/file/preview search view
(use-package dirvish
  :ensure t
  :init
  (dirvish-override-dired-mode))

;; grip show markdown preview in browser,  mermaid, et
(use-package grip-mode
  :ensure t
  :defer t
  :commands (grip-mode)
  :bind (:map markdown-mode-map
              ("C-c C-g" . grip-mode))
  :config
  ;; Optional: Add GitHub credentials to avoid rate limits on image/API rendering
  ;; (setq grip-github-user "your-username")
  ;; (setq grip-github-password "your-personal-access-token")
  )

;; Define dependencies and main package for agentic processing

;; 1. Ensure dependencies are pulled from MELPA automatically
(defvar my-agent-packages '(shell-maker acp agent-shell)
  "List of packages required to run the agent-shell runtime interface.")

(dolist (pkg my-agent-packages)
  (unless (package-installed-p pkg)
    (package-install pkg)))

;; 2. REFACTORED MAC-COMPLIANT BOOTSTRAPPED LAUNCHER

;; 1. Register the functions so the compiler knows they exist
(declare-function agent-shell--dwim "agent-shell")
;;(declare-function agent-shell-make-agent-config "agent-shell")
(declare-function agent-shell--make-acp-client "agent-shell")

(eval-when-compile
  (require 'agent-shell nil t))

(defun agent-shell-start-bob-agent ()
  "Initialize an interactive buffer connected to IBM Bob.

 Connects via a strict shell-maker layout."
  (interactive)
  (require 'agent-shell)
  (let* (;; 💡 CRITICAL MAC FIX A: Force find your absolute API key string via your native zsh shell profile environment.
         ;; This ensures GUI Emacs inherits your token without manual terminal loading hacks.
         (retrieved-key (or (getenv "BOBSHELL_API_KEY")
                            (string-trim (shell-command-to-string "zsh -lic 'echo $BOB_API_KEY'"))))
         ;; 💡 CRITICAL MAC FIX B: Explicitly find the absolute path to your binary so Emacs doesn't throw path errors.
         (bob-path (or (executable-find "bob")
                       (string-trim (shell-command-to-string "zsh -lic 'which bob'")))))

    ;; Operational Fallback Safeguard
    (if (string-empty-p retrieved-key)
        (user-error "Emacs Error: BOB_API_KEY was not found. Please export it inside your ~/.zshrc profile file")

      ;; Execute modern verified constructor layout safely
      (agent-shell--dwim
       :config
       (agent-shell-make-agent-config
        :identifier 'ibm-bob
        :mode-line-name "IBM Bob"
        :buffer-name "IBM Bob"
        :shell-prompt "Bob> "
        :shell-prompt-regexp "^Bob> "
        :client-maker (lambda (buffer)
                        (agent-shell--make-acp-client
                         :command bob-path
                         :command-params '("acp" "--accept-license" "--trust")
                         :environment-variables
                         (list (format "BOB_API_KEY=%s" retrieved-key))
                         :context-buffer buffer)))
       :new-shell t))))

;; Get bob to add code inline while working in a file, refactor, and explain
;; c-x b [i r e]
(defun my/bob--target-bounds ()
  "Return (BEG . END) for active region, enclosing top-level defun, or current paragraph."
  (cond
   ((use-region-p)
    (cons (region-beginning) (region-end)))
   ((bounds-of-thing-at-point 'defun)
    (bounds-of-thing-at-point 'defun))
   (t
    (cons (save-excursion (backward-paragraph) (skip-chars-forward " \t\n") (point))
          (save-excursion (forward-paragraph) (skip-chars-backward " \t\n") (point))))))

(defun my/bob-implement-comment-in-file ()
  "Implement the comment at point or active region directly in the file."
  (interactive)
  (let* ((file (or (buffer-file-name)
                   (user-error "Buffer must be visiting a saved file")))
         (bounds (my/bob--target-bounds))
         (beg (car bounds))
         (end (cdr bounds))
         (code (buffer-substring-no-properties beg end))
         (prompt (format "In file `%s` (lines %d-%d), implement the Clojure code described by this comment directly in the file right below the comment. Apply the edit directly to the file:\n\n%s"
                         file (line-number-at-pos beg) (line-number-at-pos end) code)))
    (save-buffer)
    (deactivate-mark)
    (agent-shell-insert :text prompt :submit t)))

(defun my/bob-refactor-in-file (instruction)
  "Refactor the selected region or enclosing Clojure top-level form in place."
  (interactive "sRefactor instruction: ")
  (let* ((file (or (buffer-file-name)
                   (user-error "Buffer must be visiting a saved file")))
         (bounds (my/bob--target-bounds))
         (beg (car bounds))
         (end (cdr bounds))
         (code (buffer-substring-no-properties beg end))
         (prompt (format "In file `%s` (lines %d-%d), refactor the following Clojure form according to this instruction: \"%s\". Replace the form directly in the file (do not just print it in chat):\n\n%s"
                         file (line-number-at-pos beg) (line-number-at-pos end) instruction code)))
    (save-buffer)
    (deactivate-mark)
    (agent-shell-insert :text prompt :submit t)))

(defun my/bob-explain-in-file (&optional as-comments)
  "Explain the selected region or enclosing Clojure form.
With prefix arg (C-u), insert the explanation as ;; comments above the form in the file."
  (interactive "P")
  (let* ((file (or (buffer-file-name)
                   (user-error "Buffer must be visiting a saved file")))
         (bounds (my/bob--target-bounds))
         (beg (car bounds))
         (end (cdr bounds))
         (code (buffer-substring-no-properties beg end))
         (prompt (if as-comments
                     (format "In file `%s` (lines %d-%d), add a concise Clojure docstring and brief inline `;;` comments explaining how this function works directly in the file:\n\n%s"
                             file (line-number-at-pos beg) (line-number-at-pos end) code)
                   (format "Briefly explain what this Clojure code from `%s` (lines %d-%d) does, including any edge cases:\n\n%s"
                           file (line-number-at-pos beg) (line-number-at-pos end) code))))
    (save-buffer)
    (deactivate-mark)
    (agent-shell-insert :text prompt :submit t)))

(with-eval-after-load 'clojure-mode
  (define-key clojure-mode-map (kbd "C-c b i") #'my/bob-implement-comment-in-file)
  (define-key clojure-mode-map (kbd "C-c b r") #'my/bob-refactor-in-file)
  (define-key clojure-mode-map (kbd "C-c b e") #'my/bob-explain-in-file))

(global-display-line-numbers-mode -1)
