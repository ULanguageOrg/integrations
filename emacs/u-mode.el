;;; u-mode.el --- Major mode for the U programming language -*- lexical-binding: t; -*-

;; Author: ULanguage <hello@ulanguage.org>
;; Version: 1.0.0
;; Keywords: languages u
;; URL: https://ulanguage.org

;;; Commentary:
;; Provides syntax highlighting, indentation, and LSP integration
;; for the U programming language.  Install u2c and add it to PATH
;; for LSP support via eglot or lsp-mode.

;;; Code:

(defgroup u nil
  "Major mode for the U programming language."
  :group 'languages)

(defvar u-mode-syntax-table
  (let ((st (make-syntax-table)))
    (modify-syntax-entry ?/ ". 12" st)
    (modify-syntax-entry ?\n ">" st)
    (modify-syntax-entry ?\" "\"" st)
    (modify-syntax-entry ?\' "\"" st)
    (modify-syntax-entry ?\` "\"" st)
    (modify-syntax-entry ?_ "w" st)
    st)
  "Syntax table for `u-mode'.")

(defconst u-font-lock-keywords
  (let* ((types '("I" "U" "N" "S" "L" "B" "D" "Q" "R" "Tree"
                  "I8" "I16" "I32" "I64" "U8" "U16" "U32" "U64" "R32" "R64"))
         (constants '("none" "true" "false"))
         (types-re (regexp-opt types 'words))
         (constants-re (regexp-opt constants 'words)))
    `(;; Doc comments
      ("///.*" . font-lock-doc-face)
      ;; Doc tags
      ("@\\(intent\\|constraint\\|perf\\|example\\|security\\|generated\\|param\\|return\\|throws\\)\\b"
       . font-lock-preprocessor-face)
      ;; Function declarations
      ("^\\s-*\\(?:a\\s-+\\)?\\(?:z\\s-+\\)?\\(?:u\\s-+\\)?f\\s-+\\([a-zA-Z_][a-zA-Z0-9_]*\\)"
       (1 font-lock-function-name-face))
      ;; Data declarations
      ("^\\s-*d\\s-+\\([A-Z][a-zA-Z0-9_]*\\)" (1 font-lock-type-face))
      ;; Import
      ("^\\s-*\\(o\\)\\s-+" (1 font-lock-keyword-face))
      ;; Declaration keywords at start of line
      ("^\\s-*\\([afdzou]\\)\\(?:\\s-\\|$\\)" (1 font-lock-keyword-face))
      ;; Return
      ("\\(r\\)\\s-*=>" (1 font-lock-keyword-face))
      ;; This
      ("\\(t\\)\\." (1 font-lock-builtin-face))
      ;; Infinity
      ("\\bw\\b" . font-lock-constant-face)
      ;; Exception and event
      ("\\(x\\)\\s-+[A-Z]" (1 font-lock-keyword-face))
      ("\\(e\\)(" (1 font-lock-keyword-face))
      ;; Modifiers
      ("\\+[MEDRNAVG]" . font-lock-preprocessor-face)
      ;; Types
      (,types-re . font-lock-type-face)
      ;; Class types
      ("\\b[A-Z][a-zA-Z0-9_]*\\b" . font-lock-type-face)
      ;; Constants
      (,constants-re . font-lock-constant-face)
      ;; Operators
      ("=>\\|->\\|<<\\|::\\|\\.\\.\\|\\?\\?" . font-lock-builtin-face)))
  "Font lock keywords for `u-mode'.")

(defun u-indent-line ()
  "Indent current line as U code."
  (interactive)
  (let ((indent 0)
        (prev-indent 0))
    (save-excursion
      (forward-line -1)
      (while (and (not (bobp)) (looking-at "^\\s-*$"))
        (forward-line -1))
      (setq prev-indent (current-indentation))
      (when (looking-at ".*[:(]\\s-*$\\|^\\s-*\\(?:a\\s-+\\)?\\(?:z\\s-+\\)?\\(?:u\\s-+\\)?[fd]\\s-")
        (setq indent (+ prev-indent tab-width))))
    (when (< indent 0) (setq indent 0))
    (indent-line-to indent)))

;;;###autoload
(define-derived-mode u-mode prog-mode "U"
  "Major mode for the U programming language."
  :syntax-table u-mode-syntax-table
  (setq-local font-lock-defaults '(u-font-lock-keywords))
  (setq-local indent-line-function #'u-indent-line)
  (setq-local tab-width 1)
  (setq-local indent-tabs-mode t)
  (setq-local comment-start "// ")
  (setq-local comment-end ""))

;;;###autoload
(add-to-list 'auto-mode-alist '("\\.u\\'" . u-mode))

;; LSP integration (eglot)
(with-eval-after-load 'eglot
  (add-to-list 'eglot-server-programs '(u-mode "u2c" "--lsp")))

(provide 'u-mode)
;;; u-mode.el ends here
