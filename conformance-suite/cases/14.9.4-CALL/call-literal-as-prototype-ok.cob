      *>--- conformance-case
      *> id: call-literal-as-prototype-ok
      *> rules: [2002-SR-14.8.4.2-2, 2014-SR-14.9.4.2-2,
      *>    SR-14.9.4.3-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of call-numeric-literal-as-prototype and of
      *> call-zero-length-literal-as-prototype: literal-1 is an
      *> alphanumeric literal of more than one character, the name of
      *> the program, which is called.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3LIACS IS PROTOTYPE.
       PROCEDURE DIVISION.
       END PROGRAM P3LIACS.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3LIAC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM P3LIACS.
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "P3LIACS" AS P3LIACS
           DISPLAY "RETURNED"
           STOP RUN.
       END PROGRAM P3LIAC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3LIACS.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "CALLED"
           GOBACK.
       END PROGRAM P3LIACS.
