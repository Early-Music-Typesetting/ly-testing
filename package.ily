\version "2.24.4"
\include "ly-project-manager/publish.ily"

#(use-modules (srfi srfi-64))

#(define-public ly-module-version:testing "0.0.0")

%{
%
%   Simple test runner based on Guile 3 SFRI-64.
%
% %}

#(define (testing:run bool)
  (test-runner-factory
   (if bool
    (lambda () (testing:runner)) ;; Defined below.
    (lambda () (test-runner-null)))))

#(testing:run #t)

%{
%
%   Utilities
%
% %}

#(define* (testing:msg #:rest strings)
  (display (string-concatenate (append '("\n┌💠─💠─💠─\n") strings '("\n└💠─💠─💠─\n")))))

#(define* (testing:err #:rest strings)
  (ly:error (string-concatenate (append '("\n┌💠─🥀─💠─\n") strings '("\n└💠─🥀─💠─\n")))))

#(define* (testing:warn #:rest strings)
  (ly:warning (string-concatenate (append '("\n┌💠─💥─💠─\n") strings '("\n└💠─💥─💠─\n")))))

%{
%
% Definitions for SRFI-64 callbacks.
%
% %}

#(define (testing:on-bad-count-simple runner actual-count expected-count)
  "Log the discrepancy between expected and actual test counts."
  (testing:warn "Expected to run " expected-count " tests, but " expected-count actual-count " was executed."))

#(define (testing:on-bad-end-name-simple runner begin-name end-name)
  "Log the discrepancy between the -begin and -end suite names."
  (testing:err "Suite name mismatch: test-begin (" begin-name ") =/= test-end (" end-name ")."))

#(define (testing:on-final-simple runner)
  "Display summary of the test suite."
  ;; TO DO: elaborate!
  (testing:msg "Test suite finished.")
  (for-each (λ (x)
              (let ((count ((cdr x) runner)))
                (when (> count 0)
                  (format #t "*** # of ~a: ~a~%" (car x) count))))
            `(("expected passes    " . ,test-runner-pass-count)
              ("expected failures  " . ,test-runner-xfail-count)
              ("unexpected passes  " . ,test-runner-xpass-count)
              ("unexpected failures" . ,test-runner-fail-count)
              ("skips              " . ,test-runner-skip-count))))

#(define (testing:on-group-begin-simple runner suite-name count)
  "Log that the group is beginning."
  (testing:msg "Entering test group: *" suite-name "* (" count "):"))

#(define (testing:on-group-end-simple runner)
  "Log that the group is ending."
  ;; There is no portable way to get the test group name.
  (testing:msg "Leaving test group: " (car (test-runner-group-stack runner))))

#(define (testing:on-test-begin-simple runner)
  "Do nothing." ; ???
  #f)

#(define (testing:on-test-end-simple runner)
  "Log that test is done."
  (define (maybe-print-prop prop pretty?)
    (let* ((val (test-result-ref runner prop))
           (val (string-trim-both
                 (with-output-to-string
                   (λ ()
                     (if pretty?
                         (pretty-print val #:per-line-prefix "             ")
                         (if (ly:music? val)
                          (display-scheme-music val)
                          (display val))))))))
      (when val
        (format #t "~a: ~a~%" prop val))))

  (let ((result-kind (test-result-kind runner)))
    ;; Skip tests not executed due to run list.
    (when result-kind
      (format #t "* ~:@(~a~): ~a~%"
              result-kind
              (test-runner-test-name runner))
      (unless (member result-kind '(pass xfail))
        (maybe-print-prop 'source-file    #f)
        (maybe-print-prop 'source-line    #f)
        (maybe-print-prop 'source-form    #t)
        (maybe-print-prop 'expected-value #f)
        (maybe-print-prop 'expected-error #t)
        (maybe-print-prop 'actual-value   #f)
        (maybe-print-prop 'actual-error   #t))))
)

















%{
%   Define test runner
%   (currently based on test-runner-simple).
%
%   TO DO:
%   – improve formatting of the test results:
%       * make "accumulative" test group per file (and inner tests as a group),
%       * passed test are hidden (is it a good solution?),
%       * nested tests have deeper intendation.
%   – remove redundant code (after update to Guile 3)
% %}
#(define (testing:runner)
  "Creates a new simple test-runner, that prints errors and a summary on the
standard output port."
  (let ((r (test-runner-simple)))
    (test-runner-reset r)

    (test-runner-on-bad-count!    r testing:on-bad-count-simple)
    (test-runner-on-bad-end-name! r testing:on-bad-end-name-simple)
    (test-runner-on-final!        r testing:on-final-simple)
    (test-runner-on-group-begin!  r
     (lambda (runner suite-name count)
      (newline)
      (testing:on-group-begin-simple runner suite-name count)
     ))
    (test-runner-on-group-end!    r testing:on-group-end-simple)
    (test-runner-on-test-begin!   r testing:on-test-begin-simple)
    (test-runner-on-test-end!     r testing:on-test-end-simple)

    ;(test-runner-run-list!        r (make-parameter #f))
    r))

%{
% Setting the test runner to ours
%}

#(define-syntax-rule-public (testing name body ...)
  (begin
   (test-begin name)
    (let () body ...)
   (test-end name)
))
