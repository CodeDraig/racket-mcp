#lang racket/base
(require compiler/find-exe rackunit racket/file racket/runtime-path racket/system)
(define-runtime-path fixture "../dev/workflow-match-worker.rkt")
(define dir (make-temporary-file "mcp-match-process-~a" 'directory))
(define worker (build-path dir "workflow-match-worker.rkt"))
(define state (build-path dir "state.sqlite"))
(define continuation (build-path dir "continuation.json"))
(define counter (build-path dir "counter.txt"))
(dynamic-wind void
  (lambda ()
    ;; Each process loads the same fresh worker source with the installed SDK.
    (copy-file fixture worker)
    (check-true (system* (find-exe) worker "start" state continuation counter))
    (check-equal? (file->string counter) "matched\n")
    (check-true (system* (find-exe) worker "resume" state continuation counter))
    (check-equal? (file->string counter) "matched\n")
    (check-true (system* (find-exe) worker "resume" state continuation counter))
    (check-equal? (file->string counter) "matched\n"))
  (lambda () (delete-directory/files dir)))
