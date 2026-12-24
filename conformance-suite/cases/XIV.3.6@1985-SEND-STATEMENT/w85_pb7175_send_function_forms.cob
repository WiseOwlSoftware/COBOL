      *>--- conformance-case
      *> id: w85_pb7175_send_function_forms
      *> rules: [1985-SR-XIV.3.6.3-6]
      *> accept: [85]
      *> requires: [communication-facility-removed-2014, intrinsic-function-module]
      *> source-format: fixed
      *>---
      *> 85-only portable witness (kb/Work PB7175): "If identifier-1 is
      *> a function-identifier, it must reference an alphanumeric
      *> function." (§1985:XIV.3.6.3 SR6). The SEND names the
      *> alphanumeric function UPPER-CASE as its FROM operand. The
      *> function-identifier belongs to the Intrinsic Function module,
      *> an addendum to the 1985 standard ("The availability of
      *> function-identifiers is dependent on whether the Intrinsic
      *> Function module is supported by the implementation.",
      *> §1985:VI.1.3.5), so the program is in a file of its own: the
      *> SEND forms that need only the Communication module are in
      *> w85_pb7024_send_forms_accepted.
      *> The SEND sits in a paragraph no statement reaches, so none is
      *> executed: the destinations "must have been previously defined
      *> to the message control system (MCS)" (§1985:XIV.2.2.4 GR4) by
      *> the implementor's means, and the program asks nothing of
      *> them. The format is kept at compile time whether or not a
      *> statement runs, so the one line the run shows is the same
      *> under every implementor.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W85P7175F.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T-A PIC X(5) VALUE "hello".
       COMMUNICATION SECTION.
       CD  COUT FOR OUTPUT
           DESTINATION COUNT IS OUT-CNT
           TEXT LENGTH IS OUT-LEN
           STATUS KEY IS OUT-STAT
           ERROR KEY IS OUT-ERR
           SYMBOLIC DESTINATION IS OUT-DEST.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "SEND FUNCTION ACCEPTED".
           STOP RUN.
       NEVER-REACHED.
           SEND COUT FROM FUNCTION UPPER-CASE (T-A) WITH EMI.
