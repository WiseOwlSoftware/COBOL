      *>--- conformance-case
      *> id: string_pointer_fits_a_national_receiver
      *> rules: [SR-14.9.43.3-7, 2014-SR-14.9.39.2-7,
      *>    2002-SR-14.8.39.2-6]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:14.9.43.3 SR7 (§2014:14.9.39.2 SR7, §2002:14.8.39.2 SR6):
      *> identifier-4 is "of sufficient size to contain a value equal to
      *> 1 plus the size of the data item referenced by identifier-3". R
      *> has 60 national character positions, so the value is 61 and PIC
      *> 99 is enough. Fails if the size of R is taken in bytes, where a
      *> national character has two or more: the program is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STRPNAT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC N(60).
       01 P PIC 99 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-P.
           STRING N"AB" DELIMITED BY SIZE INTO R WITH POINTER P
           IF P = 3 AND R (1:2) = N"AB"
               DISPLAY "FITS"
           ELSE
               DISPLAY "NOT TRANSFERRED"
           END-IF
           STOP RUN.
