;;; greenit-light-theme.el --- Greenit green-injected Emacs theme -*- lexical-binding: t -*-
;;; Recipe: energreen, slightly greener — every neutral hue-shifted toward
;;; green, every accent a green derivative.

(deftheme greenit-light
  "Greenit: a green-injected theme family — light variant.
Every neutral is hue-shifted toward green; every accent is a green derivative."
  :family 'greenit
  :kind 'color-scheme
  :background-mode 'light)

(custom-theme-set-faces
 'greenit-light
  ;; UI
 '(default ((t (:foreground "#24382C" :background "#F2F7EF"))))
 '(cursor ((t (:background "#237635" :foreground "#F2F7EF"))))
 '(region ((t (:background "#237635" :foreground "#F2F7EF"))))
 '(hl-line ((t (:background "#E6EFE2"))))
 '(fringe ((t (:background "#F2F7EF"))))
 '(mode-line ((t (:foreground "#24382C" :background "#E6EFE2" :bold t))))
 '(mode-line-inactive ((t (:foreground "#56695C" :background "#F2F7EF"))))
 '(mode-line-buffer-id ((t (:bold t :foreground "#237635" :background "#E6EFE2"))))
 '(mode-line-highlight ((t (:foreground "#5A6928" :background "#E6EFE2" :weight bold))))
 '(minibuffer-prompt ((t (:bold t :foreground "#755A6D"))))

 ;; Syntax — mirrors colors/greenit.vim
 '(font-lock-comment-face ((t (:foreground "#56695C" :slant italic))))
 '(font-lock-keyword-face ((t (:foreground "#755A6D" :weight bold))))
 '(font-lock-function-name-face ((t (:foreground "#2A7960" :weight bold))))
 '(font-lock-string-face ((t (:foreground "#237635"))))
 '(font-lock-variable-name-face ((t (:foreground "#24382C"))))
 '(font-lock-type-face ((t (:foreground "#257665"))))
 '(font-lock-constant-face ((t (:foreground "#755A6D"))))
 '(font-lock-builtin-face ((t (:foreground "#24382C"))))
 '(font-lock-preprocessor-face ((t (:foreground "#755A6D"))))
 '(font-lock-warning-face ((t (:foreground "#9A4F43"))))
 '(font-lock-number-face ((t (:foreground "#257665"))))
 '(font-lock-operator-face ((t (:foreground "#5A6928"))))

 ;; Diff / org / misc
 '(diff-added ((t (:foreground "#237635" :background "#E6EFE2"))))
 '(diff-removed ((t (:foreground "#9A4F43" :background "#E6EFE2"))))
 '(diff-changed ((t (:foreground "#5A6928" :background "#E6EFE2"))))
 '(org-code ((t (:foreground "#237635"))))
 '(org-link ((t (:foreground "#257665" :underline t))))
 '(org-todo ((t (:weight bold :foreground "#755A6D"))))

 ;; Highlights
 '(highlight ((t (:foreground "#24382C" :background "#5A6928"))))
 '(link ((t (:foreground "#257665" :underline t))))
 '(error ((t (:foreground "#9A4F43" :weight bold))))
 '(warning ((t (:foreground "#5A6928"))))

 ;; Completion / UI extras
 '(company-preview ((t (:background "#E6EFE2" :foreground "#24382C"))))
 '(company-tooltip ((t (:foreground "#24382C" :background "#E6EFE2" :bold t))))
 '(magit-section-heading ((t (:foreground "#237635" :weight bold))))
 '(magit-item-highlight ((t (:background "#E6EFE2")))))

(provide-theme 'greenit-light)
;;; greenit-light-theme.el ends here
