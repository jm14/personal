;; -*- lexical-binding: t; -*-
(defun my/shell-no-echo ()
  (setq-local comint-process-echoes t))

(add-hook 'shell-mode-hook #'my/shell-no-echo)
