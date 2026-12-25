      *>--- conformance-case
      *> id: 2002-RV-15_26-p2
      *> rules: [2002-RV-15.53-p2, 2014-RV-15.61-p2]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> Type national of NATIONAL-OF (§2002:15.53 p2): it stands as
      *> argument-1 of DISPLAY-OF, which shall be of class national. Of
      *> type alphanumeric the reference in DISPLAY-OF is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NATFN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X-ITEM PIC X(2).
       PROCEDURE DIVISION.
           MOVE FUNCTION DISPLAY-OF (FUNCTION NATIONAL-OF ("AB"))
               TO X-ITEM
           IF X-ITEM = "AB"
               DISPLAY "ROUNDTRIP OK"
           ELSE
               DISPLAY "ROUNDTRIP BAD"
           END-IF
           STOP RUN.
