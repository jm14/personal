;; -*- lexical-binding: t; -*-
;; Use non-native fullscreen so Emacs fills the current Space
;; instead of sliding into a separate macOS fullscreen desktop
(setq ns-use-native-fullscreen nil)

;; Apply fullscreen and strip window decorations on every frame
(setq default-frame-alist
      '((fullscreen . fullboth)
        (undecorated . t)
        ;;(tool-bar-lines . 0)
        (vertical-scroll-bars . right)
        (scroll-bar-width . 15)
        (horizontal-scroll-bars . nil)))

;; Remove inner side gutters (fringes) and split-window divider bars
(fringe-mode 0)
(window-divider-mode -1)
