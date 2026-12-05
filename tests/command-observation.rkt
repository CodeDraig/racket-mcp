#lang racket/base
(require compiler/find-exe rackunit racket/file racket/runtime-path racket/system mcp/scenario)
(define-runtime-path fixture "../dev/command-observation-server.rkt")
(define-runtime-path command "../mcp/command.rkt")
(define directory (make-temporary-file "command-observation-~a" 'directory))
(dynamic-wind
  void
  (lambda ()
    ;; Package setup omits the development collection from compilation.
    (define server (build-path directory "command-observation-server.rkt"))
    (copy-file fixture server)
    (unless (system* (find-exe) "-l-" "raco" "make" server)
      (error 'command-observation "could not compile the server fixture"))
    ;; Exercise the file, library, and raco command entries.
    (for ([entry (list (list (find-exe) command)
                       (list (find-exe) "-l" "mcp/command" "--")
                       (list (find-exe) "-l-" "raco" "mcp"))])
      (test-case (format "command captures ordinary dependencies: ~s" entry)
        (call-with-scenario-process (append entry (list "serve" server))
          (lambda (session)
            (define response (scenario-process-call session "tools/call" (hasheq 'name "observed-build")))
            (check-false (hash-has-key? response 'error) (format "~s" response))
            (define result (hash-ref response 'result))
            (check-equal? (hash-ref result 'resultType) "complete")
            (define counts
              (read (open-input-string (hash-ref (car (hash-ref result 'content)) 'text))))
            (check-true (> (car counts) 20))
            (check-true (> (cadr counts) 0))
            (check-equal? (caddr counts) '())
            (define baseline-response
              (scenario-process-call session "tools/call" (hasheq 'name "capture-baseline")))
            (check-false (hash-has-key? baseline-response 'error) (format "~s" baseline-response))
            (define baseline
              (read (open-input-string
                      (hash-ref (car (hash-ref (hash-ref baseline-response 'result) 'content)) 'text))))
            ;; Capture includes all observed dynamic declarations as well as static
            ;; imports. Every ordinary dependency must have actual code evidence.
            (check-equal? (caddr baseline) '())
            (check-true (pair? (car baseline)))
            (check-equal? (car baseline) (cadr baseline)))
          #:timeout 15))))
  (lambda () (delete-directory/files directory)))
