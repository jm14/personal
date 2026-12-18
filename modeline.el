;; Minimal mode line: file name, major mode, edited?, read-only?
;; Minimal mode line: file name, line:col, major mode, edited?, read-only?
(setq-default mode-line-format
              '(" "
                "%b"
                "  "
                "%l:%c"
                "  "
                mode-name
                "  "
                (:eval (if (buffer-modified-p) "[edited]" ""))
                (:eval (if buffer-read-only " [RO]" ""))))
