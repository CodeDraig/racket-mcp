#lang info
;; Development executables are run explicitly by the verification scripts.
;; This is a collection in the multi-collection source package, so installation
;; compilation policy belongs here rather than in the package-root info file.
(define compile-omit-paths 'all)
;; These standalone clients and workers need arguments supplied by their callers.
(define test-omit-paths
  '("cancellation-client.rkt"
    "conformance-auth-client.rkt"
    "conformance-client.rkt"
    "kernel-observation-worker.rkt"
    "native-executable-worker.rkt"
    "resource-subscription-client.rkt"
    "tls-probe.rkt"))
