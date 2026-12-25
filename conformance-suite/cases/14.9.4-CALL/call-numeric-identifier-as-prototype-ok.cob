      *>--- conformance-case
      *> id: call-numeric-identifier-as-prototype-ok
      *> rules: [2002-SR-14.8.4.2-1, 2014-SR-14.9.4.2-1,
      *>    SR-14.9.4.3-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of call-numeric-identifier-as-prototype: the item
      *> before AS is alphanumeric and holds the name of the program,
      *> which is called.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3NIACS IS PROTOTYPE.
       PROCEDURE DIVISION.
       END PROGRAM P3NIACS.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3NIAC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM P3NIACS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-NAME PIC X(8) VALUE "P3NIACS".
       01 W-NUM PIC 9(8) VALUE 12345678.
       PROCEDURE DIVISION.
       MAIN-P.
           CALL W-NAME AS P3NIACS
           DISPLAY "RETURNED"
           STOP RUN.
       END PROGRAM P3NIAC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3NIACS.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "CALLED"
           GOBACK.
       END PROGRAM P3NIACS.
