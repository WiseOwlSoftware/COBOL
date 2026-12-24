      *>--- conformance-case
      *> id: r85-redefinition-with-variable-occurrence-item
      *> rules: [1985-SR-VI.5.10.3-5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §1985:VI.5.10.3 SR5: "Neither the original definition nor the
      *> redefinition can include a variable occurrence data item."
      *> The redefinition B contains the variable occurrence data item
      *> T.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OWN85C09.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 2.
       01  G.
           05  A PIC X(6).
           05  B REDEFINES A.
               10  T PIC X OCCURS 1 TO 6 TIMES DEPENDING ON N.
       PROCEDURE DIVISION.
       M.
           DISPLAY "RUN".
           STOP RUN.
