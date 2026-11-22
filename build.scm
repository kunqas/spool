#!/usr/bin/env -S guile -s
!#

;; SPDX-FileCopyrightText: 2026 kunqa <kunqa@disroot.org>
;; SPDX-License-Identifier: GPL-3.0-or-later

(use-modules (ice-9 textual-ports)
             (ice-9 ftw)
             (ice-9 regex))

(define (read-file path)
  (call-with-input-file path get-string-all))

;; Remove SPDX comments from templates.
(define (remove-spdx-comments content)
  (regexp-substitute/global
   #f "<!-- SPDX-[^>]*-->\\n?"
   content
   'pre
   'post))

(define header
  (remove-spdx-comments (read-file "templates/header.html")))

(define footer
  (remove-spdx-comments (read-file "templates/footer.html")))

;; Create license files for image assets.
(define (create-image-licenses directory)
  (ftw directory
       (lambda (file _ flag)
         (when (and (eq? flag 'regular)
                    (or (string-suffix? ".png" file)
                        (string-suffix? ".jpg" file)
                        (string-suffix? ".jpeg" file)
                        (string-suffix? ".xcf" file)))
           (let ((license-file (string-append file ".license")))
             (unless (file-exists? license-file)
               (call-with-output-file license-file
                 (lambda (p)
                   (display
                    "SPDX-FileCopyrightText: 2026 kunqa <kunqa@disroot.org>\nSPDX-License-Identifier: CC-BY-SA-4.0\n"
                    p))))))
         #t)))

(create-image-licenses "assets")

;; Build HTML pages.
(ftw "src"
     (lambda (file _ flag)
       (when (and (eq? flag 'regular)
                  (string-suffix? ".html" file))
         (let* ((body (read-file file))
                (m (string-match "<!-- TITLE: ([^\n]+) -->" body))
                (title (string-append
                        "Spool - "
                        (if m (match:substring m 1) "Home")))
                (out (substring file 4)))
           (system* "mkdir" "-p" (dirname out))
           (call-with-output-file out
             (lambda (p)
               (put-string
                p
                (regexp-substitute/global
                 #f "\\{\\{TITLE\\}\\}"
                 header
                 'pre title 'post))
               (put-string p body)
               (put-string p footer)))))
       #t))
