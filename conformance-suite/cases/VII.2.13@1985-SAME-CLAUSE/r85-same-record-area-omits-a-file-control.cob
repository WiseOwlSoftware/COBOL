      *>--- conformance-case
      *> id: r85-same-record-area-omits-a-file-control
      *> rules: [1985-SR-VII.2.13.3-3]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VII.2.13.3 SR3: "If one or more file-names of a SAME
      *> AREA clause appear in a SAME RECORD AREA clause, all of the
      *> file-names in that SAME AREA clause must appear in the SAME
      *> RECORD AREA clause." The program without the violation; the
      *> control of r85-same-record-area-omits-a-file.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85ADC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "R85ADC1.DAT".
           SELECT F2 ASSIGN TO "R85ADC2.DAT".
           SELECT F3 ASSIGN TO "R85ADC3.DAT".
       I-O-CONTROL.
           SAME AREA FOR F1 F2 SAME RECORD AREA FOR F1 F2 F3.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1-REC PIC X(5).
       FD  F2.
       01  F2-REC PIC X(5).
       FD  F3.
       01  F3-REC PIC X(5).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
