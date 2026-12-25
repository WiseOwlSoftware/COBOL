      *>--- conformance-case
      *> id: perform-exception-name-alone-and-with-file
      *> rules: [SR-14.9.28.3-15]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: perform-exception-name-alone-and-with-file-control
      *> source-format: fixed
      *>---
      *> §2023:14.9.28.3 SR15: "All instances of an exception-name
      *> shall be specified only once in a format 3 PERFORM statement
      *> unless done so in conjunction with different file-names."
      *> EC-I-O-AT-END is specified once alone and once with a
      *> file-name, so its two instances are not in conjunction with
      *> different file-names.
      *> Fails if the names of the two forms are kept in two lists, or
      *> if the pair of exception-name and file-name is what is
      *> compared.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PFXAF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pfxaff.dat".
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-R PIC X(5).
       PROCEDURE DIVISION.
       MAIN-PARA.
           PERFORM
               DISPLAY "BODY"
           WHEN EC-I-O-AT-END
               DISPLAY "A"
<<         WHEN EC-I-O-AT-END FILE F
               DISPLAY "B"
           END-PERFORM
           DISPLAY "DONE"
           STOP RUN.
