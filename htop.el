;;; htop.el --- Run htop inside a dedicated vterm buffer -*- lexical-binding: t; -*-

(use-package vterm
  :ensure t)

(defun htop ()
  "Switch to an existing *htop* vterm buffer, or start a new one running htop."
  (interactive)
  (let ((buf-name "*htop*"))
    (if-let ((buf (get-buffer buf-name)))
        (switch-to-buffer-other-window buf)
      (let ((vterm-shell "htop")
            ;; Automatically close the buffer & window when you press 'q' in htop
            (vterm-kill-buffer-on-exit t))
        (vterm-other-window buf-name)))))

;; Optional: bind it to Prelude's C-c user namespace (e.g., C-c h)
(global-set-key (kbd "C-c h") #'htop)

;;; htop.el ends here
