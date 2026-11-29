;;; treefmt-elisp.el --- Format Emacs Lisp files for treefmt -*- lexical-binding: t -*-

;;; Commentary:

;; Format each Emacs Lisp file named on the command line in place, at a
;; width of 72 columns, as the elisp formatter of treefmt.nix.
;; elisp-autofmt lays out the code, Emacs indents it, and Emacs fills
;; the comments and the documentation strings.  Filling leaves code
;; alone, since it can split an expression or a string.  It also leaves
;; the first line of a file, the headings of three semicolons, and the
;; first line of each documentation string as they are.  Run it as
;; `emacs -Q --batch -l treefmt-elisp.el FILE...', with elisp-autofmt on
;; the load path and elisp-autofmt-python-bin naming Python 3.

;;; Code:

(require 'elisp-autofmt)

(defconst treefmt-elisp-width 72
  "Column that code, comments, and documentation strings fill to.")

(defun treefmt-elisp--comment-indentation ()
  "Return the indentation of the line at point if it is a plain comment.
A plain comment line holds two semicolons and a space, then text that
does not start with a space.  Three semicolons start a heading, and
further spaces start preformatted text, so neither is plain."
  (and (not (nth 8 (syntax-ppss)))
       (looking-at "\\([ \t]*\\);; [^ \t\n]")
       (match-string 1)))

(defun treefmt-elisp--fill-comments ()
  "Fill each paragraph of plain comment lines after the first line.
A paragraph is a run of plain comment lines with the same indentation."
  (goto-char (point-min))
  (forward-line 1)
  (while (not (eobp))
    (let ((indentation (treefmt-elisp--comment-indentation)))
      (if (not indentation)
          (forward-line 1)
        (let ((start (point)))
          (while (and (not (eobp))
                      (equal
                       (treefmt-elisp--comment-indentation)
                       indentation))
            (forward-line 1))
          (let ((end (point-marker)))
            (save-restriction
              (narrow-to-region start end)
              (goto-char (point-min))
              (fill-comment-paragraph))
            (goto-char end)
            (set-marker end nil)))))))

(defun treefmt-elisp--docstring-end ()
  "Return the end of the documentation string at point, or nil."
  (let ((ppss (syntax-ppss)))
    (and (nth 1 ppss)
         (not (nth 8 ppss))
         (looking-at-p "\"")
         (lisp-string-in-doc-position-p (nth 1 ppss) (point))
         (save-excursion
           (forward-sexp)
           (point)))))

(defun treefmt-elisp--fill-docstrings ()
  "Fill each documentation string, except for its first line.
A paragraph with a line that starts with a space is preformatted, and
stays as it is."
  (goto-char (point-min))
  (while (re-search-forward "\"" nil t)
    (backward-char)
    (let ((end (treefmt-elisp--docstring-end)))
      (if (not end)
          (forward-char)
        (setq end (copy-marker end))
        (forward-line 1)
        (while (< (point) end)
          (if (looking-at-p "[ \t]*$")
              (forward-line 1)
            (let ((start (point))
                  (preformatted nil))
              (while (and (< (point) end)
                          (not (looking-at-p "[ \t]*$")))
                (when (looking-at-p "[ \t]")
                  (setq preformatted t))
                (forward-line 1))
              (let ((next (point-marker)))
                (unless preformatted
                  (goto-char start)
                  (lisp-fill-paragraph))
                (goto-char next)
                (set-marker next nil)))))
        (goto-char end)
        (set-marker end nil)))))

(defun treefmt-elisp-file (file)
  "Format the Emacs Lisp file FILE, and write it back if it changed."
  (with-temp-buffer
    (let ((coding-system-for-read 'utf-8-unix))
      (insert-file-contents file))
    (let ((original (buffer-string)))
      (emacs-lisp-mode)
      (setq-local
       fill-column treefmt-elisp-width
       emacs-lisp-docstring-fill-column treefmt-elisp-width
       indent-tabs-mode nil)
      (unless (elisp-autofmt-buffer)
        (error "elisp-autofmt failed on %s" file))
      ;; Without the progress messages of indent-region
      (let ((inhibit-message t))
        (indent-region (point-min) (point-max)))
      (treefmt-elisp--fill-comments)
      (treefmt-elisp--fill-docstrings)
      (unless (equal (buffer-string) original)
        (let ((coding-system-for-write 'utf-8-unix))
          (write-region nil nil file nil 'silent))))))

(while command-line-args-left
  (treefmt-elisp-file (pop command-line-args-left)))

;;; treefmt-elisp.el ends here
