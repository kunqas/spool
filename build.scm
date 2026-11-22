#!/usr/bin/env -S guile -s
!#

;; SPDX-FileCopyrightText: 2026 kunqa <kunqa@disroot.org>
;; SPDX-License-Identifier: GPL-3.0-or-later

(use-modules (ice-9 textual-ports)
             (ice-9 ftw)
             (ice-9 regex))

(define (read-file path) (call-with-input-file path get-string-all))

(define header (read-file "templates/header.html"))
(define footer (read-file "templates/footer.html"))

(system* "sh" "-c" "cp -rf static/* .")

(ftw "src"
     (lambda (file _ flag)
       (when (and (eq? flag 'regular) (string-suffix? ".html" file))
         (let* ((body (read-file file))
                (m (string-match "<!-- TITLE: ([^\n]+) -->" body))
                (title (string-append "Spool - "
                         (if m (match:substring m 1))))
                (out (substring file 4)))
           (system* "mkdir" "-p" (dirname out))
           (call-with-output-file out
             (lambda (p)
               (put-string p (regexp-substitute/global #f "\\{\\{TITLE\\}\\}" header 'pre title 'post))
               (put-string p body)
               (put-string p footer)))))
       #t))
