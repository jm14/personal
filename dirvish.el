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
