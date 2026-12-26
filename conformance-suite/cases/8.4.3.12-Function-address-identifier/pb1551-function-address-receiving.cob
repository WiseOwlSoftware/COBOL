      *>--- conformance-case
      *> id: pb1551-function-address-receiving
      *> rules: [SR-8.4.3.12.3-3, 2014-SR-8.4.2.12.2-3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB1551 review R1-1 - ISO 8.4.3.12.3 SR3: "This
      *> identifier format shall not be specified as a receiving
      *> operand." The identifier is written as identifier-3 of the
      *> RETURNING phrase of CALL, which ISO 14.9.4.3 SR9 makes a
      *> receiving operand. As an argument it is a sending operand
      *> (ISO 14.9.4.3 SR4): function_address_as_a_call_argument.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1551FA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(4).
       PROCEDURE DIVISION.
           CALL "PB1551XX" USING BY REFERENCE X
           CALL "XX" RETURNING ADDRESS OF FUNCTION PB1551F
           STOP RUN.
       END PROGRAM PB1551FA.
