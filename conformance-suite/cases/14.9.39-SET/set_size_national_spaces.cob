      *>--- conformance-case
      *> id: set_size_national_spaces
      *> rules: [GR-14.9.39.4-39]
      *> accept: {from: 2023}
      *> requires: [A.4.5]
      *> source-format: fixed
      *>---
      *> Fails if the characters added to a national item are not
      *> national spaces.
      *> §2023:14.9.39.4 GR39: "the characters that were added to
      *> data-name-3 are initialized to alphanumeric or national spaces,
      *> depending on the class of data-name-3."
      *> N goes from five characters to two and then to four, so the
      *> third and fourth are added.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETSIZEN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC N DYNAMIC LENGTH.
       PROCEDURE DIVISION.
       M-P.
           MOVE N"ABCDE" TO N
           SET SIZE OF N TO 2
           SET SIZE OF N TO 4
           IF N (1:2) = N"AB"
               DISPLAY "AB KEPT"
           END-IF
           IF N (3:1) = N" " AND N (4:1) = N" "
               DISPLAY "NATIONAL SPACES"
           ELSE
               DISPLAY "OTHER CHARACTERS"
           END-IF
           STOP RUN.
