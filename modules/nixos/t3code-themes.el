;;; t3code-themes.el --- Export Modus Vivendi palettes as t3code themes -*- lexical-binding: t -*-

;;; Commentary:

;; Write one t3code theme file per Modus Vivendi variant into
;; OUTPUT-DIR, mapping each t3code color role to an entry of the Modus
;; palette.  Run it as `emacs -Q --batch -l t3code-themes.el
;; OUTPUT-DIR'.

;;; Code:

(require 'json)
(require-theme 'modus-themes)

(defconst t3code-themes-variants
  '((modus-vivendi . "Modus Vivendi")
    (modus-vivendi-tinted . "Modus Vivendi Tinted")
    (modus-vivendi-deuteranopia . "Modus Vivendi Deuteranopia")
    (modus-vivendi-tritanopia . "Modus Vivendi Tritanopia"))
  "Modus themes to export, paired with their t3code display names.")

(defconst t3code-themes-roles
  '( ;; Window frame and toolbar
    (canvas . bg-main)
    (chrome . bg-main)
    (toolbar . bg-main)
    (toolbarForeground . fg-main)
    (toolbarBorder . bg-inactive)
    (toolbarControl . bg-inactive)
    (toolbarControlForeground . fg-main)
    (toolbarControlHover . bg-active)
    ;; Cards, popovers, and dialogs
    (surface . bg-dim)
    (surfaceRaised . bg-dim)
    (surfaceOverlay . bg-dim)
    (text . fg-main)
    (textMuted . fg-dim)
    (border . bg-inactive)
    (input . border)
    (focus . blue-intense)
    ;; Primary buttons pair the intense blue background with the main
    ;; foreground, as Modus does for prominent highlights.
    (accent . bg-blue-intense)
    (accentForeground . fg-main)
    (secondary . bg-inactive)
    (secondaryForeground . fg-main)
    (muted . bg-dim)
    (mutedForeground . fg-dim)
    (placeholder . fg-dim)
    (secondaryLabel . fg-dim)
    (iconMuted . fg-dim)
    ;; Diagnostics
    (error . err)
    (errorForeground . err)
    (errorSurface . bg-red-nuanced)
    (warning . warning)
    (warningForeground . warning)
    (warningSurface . bg-yellow-nuanced)
    (update . info)
    (updateForeground . info)
    (updateSurface . bg-cyan-nuanced)
    ;; Hover and messages, like the hl-line and completion faces
    (accentSurface . bg-hl-line)
    (accentSurfaceForeground . fg-main)
    (messageSurface . bg-inactive)
    (messageForeground . fg-main)
    (messageAction . bg-blue-intense)
    (messageActionForeground . fg-main)
    (messageActionHover . bg-completion)
    (codeBackground . bg-dim)
    (codeForeground . fg-main)
    ;; Isearch faces
    (searchMatchBackground . bg-search-lazy)
    (searchMatchForeground . fg-main)
    (searchMatchActiveBackground . bg-search-current)
    (searchMatchActiveForeground . fg-main)
    ;; Sidebar, with the completion highlight on the current thread
    (sidebar . bg-dim)
    (sidebarForeground . fg-main)
    (sidebarMutedForeground . fg-dim)
    (sidebarControlSurface . bg-inactive)
    (sidebarRowHover . bg-inactive)
    (sidebarRowActive . bg-completion)
    (sidebarRowSelected . bg-hl-line)
    (sidebarBorder . bg-inactive)
    ;; Terminal
    (terminalBackground . bg-main)
    (terminalForeground . fg-main)
    (terminalCursor . cursor)
    (terminalSelection . bg-region)
    (terminalScrollbar . bg-active)
    (terminalScrollbarHover . border))
  "T3code color roles mapped to Modus palette entries.")

(defun t3code-themes-palette (theme)
  "Return the default palette of THEME without user overrides."
  (symbol-value
   (plist-get (get theme 'theme-properties) :modus-core-palette)))

;; Modus themes 5.3 export the function that looks up a color.  Modus
;; themes 5.2, which Emacs 31 bundles, keep it private, so fall back to
;; the private name.
(defun t3code-themes-palette-value (color palette)
  "Return the value of COLOR in PALETTE, following named references."
  (if (fboundp 'modus-themes-retrieve-palette-value)
      (modus-themes-retrieve-palette-value color palette)
    (modus-themes--retrieve-palette-value color palette)))

(defun t3code-themes-file (theme name)
  "Return the t3code theme file for Modus THEME, displayed as NAME."
  (let ((palette (t3code-themes-palette theme)))
    `((version . 1)
      (name . ,name) (appearance . "dark")
      (colors
       .
       ,(mapcar
         (lambda (role)
           (cons
            (car role)
            (t3code-themes-palette-value (cdr role) palette)))
         t3code-themes-roles)))))

(let ((dir (file-name-as-directory (pop command-line-args-left))))
  (make-directory dir t)
  (dolist (variant t3code-themes-variants)
    (load-theme (car variant) t t)
    (with-temp-file (expand-file-name (format "%s.json" (car variant))
                                      dir)
      (let ((json-encoding-pretty-print t))
        (insert
         (json-encode
          (t3code-themes-file (car variant) (cdr variant)))
         "\n")))))

;;; t3code-themes.el ends here
