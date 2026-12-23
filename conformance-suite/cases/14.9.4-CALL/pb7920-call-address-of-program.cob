      *>--- conformance-case
      *> id: pb7920-call-address-of-program
      *> rules: [SR-14.9.4.3-1, SR-8.4.3.1.3-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> ISO §2023:14.9.4.3 SR1 (§2002:14.8.4.2 SR1) lets
      *> identifier-1 be a program-pointer data item. ADDRESS OF
      *> PROGRAM is an identifier (§2023:8.4.3.1.2 Format 9) that
      *> references one, so it is a CALL target. Each CALL runs
      *> PB7920SB once.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7920CA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  Q USAGE PROGRAM-POINTER.
       01  N PIC X(8) VALUE "PB7920SB".
       PROCEDURE DIVISION.
           SET Q TO ADDRESS OF PROGRAM "PB7920SB"
           CALL Q
           CALL ADDRESS OF PROGRAM "PB7920SB"
           CALL ADDRESS OF PROGRAM N
           STOP RUN.
       END PROGRAM PB7920CA.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7920SB.
       PROCEDURE DIVISION.
           DISPLAY "CALLED"
           GOBACK.
       END PROGRAM PB7920SB.
