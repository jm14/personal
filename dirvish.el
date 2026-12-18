;; -*- lexical-binding: t; -*-
;; ~/.emacs.d/personal/dirvish.el
(defun my/dirvish-open-html-in-browser (file fn)
  "Open HTML files in the default macOS browser when opened via `a'."
  (when (and (eq fn 'find-alternate-file)
             (file-regular-p file)
             (member (downcase (or (file-name-extension file) ""))
                     '("html" "htm")))
    (start-process "open-html" nil "open" (expand-file-name file))
    t))

(with-eval-after-load 'dirvish
  (add-hook 'dirvish-find-entry-hook #'my/dirvish-open-html-in-browser))

(defun my/restore-window-scroll-bars (&rest _)
  "Keep a persistent 15px right scroll bar on all non-minibuffer windows."
  (walk-windows
   (lambda (w)
     (unless (window-minibuffer-p w)
       (set-window-scroll-bars w 15 'right nil nil t)))
   nil t))

(add-hook 'dirvish-after-revert-hook #'my/restore-window-scroll-bars)
(add-hook 'window-configuration-change-hook #'my/restore-window-scroll-bars)
