      *>--- conformance-case
      *> id: suite14_display_function_pointer_control
      *> rules: [2014-SR-14.9.10.2-1, SR-14.9.11.3-1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2014:14.9.10.2 SR1: "Identifier-1 shall not reference a data
      *> item of class object or class pointer." §2023:14.9.11.3 SR1
      *> adds the class message-tag.
      *> The control of the refused operand: the marked DISPLAY names
      *> an alphanumeric item. No statement reaches it, so that no
      *> output rests on the form in which a device shows a pointer.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. W14DSPF.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-A PIC 9(3).
       01 L-R PIC 9(3).
       PROCEDURE DIVISION USING L-A RETURNING L-R.
           COMPUTE L-R = L-A + 1
           GOBACK.
       END FUNCTION W14DSPF.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W6B23743.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION W14DSPF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X  PIC X(3) VALUE "ABC".
       01 FP USAGE FUNCTION-POINTER TO W14DSPF.
       PROCEDURE DIVISION.
       MAIN-P.
           SET FP TO ADDRESS OF FUNCTION W14DSPF
           DISPLAY "TRANSLATED"
           STOP RUN.
       NOT-REACHED.
           DISPLAY X
           STOP RUN.
       END PROGRAM W6B23743.
