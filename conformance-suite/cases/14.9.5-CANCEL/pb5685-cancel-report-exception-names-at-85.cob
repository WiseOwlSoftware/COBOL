      *>--- conformance-case
      *> id: pb5685-cancel-report-exception-names-at-85
      *> rules: [GR-14.9.5.4-9]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> NEGATIVE (kb/Work PB5685). EC-REPORT-NOT-TERMINATED is an exception
      *> condition of the 2002 model (§2002:14.8.6.3 GR5); COBOL-85 has no
      *> exception conditions and no TURN directive, so the directive that
      *> enables the condition of the CANCEL's implicit CLOSE is refused there.
      *> The accepted form is pb5685_cancel_implicit_close_active_report_2023.
       >>TURN EC-REPORT-NOT-TERMINATED CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5685N.
       PROCEDURE DIVISION.
           STOP RUN.
