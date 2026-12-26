      *>--- conformance-case
      *> id: content_validation_entry_ignored_beside_another
      *> rules: [2002-GR-13.16.61.3-22, 2014-GR-13.18.63.3-23,
      *>    GR-13.18.63.4-27]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2002:13.16.61.3 GR22 (§2014:13.18.63.3 GR23,
      *> §2023:13.18.63.4 GR27): if condition-1 is not true, "that
      *> content validation entry is ignored for the purpose of the
      *> current VALIDATE statement and the effect is as though that
      *> content validation entry had been omitted." The entry of A
      *> has no WHEN phrase and stays in effect; the entry of B has one.
      *> With W-ON "N" the allowed set is A alone: A is valid, B and Q
      *> are not. With "Y" it is the union of the two entries: A and B
      *> are valid, Q is not.
      *> The first status item holds E after an error on content, the
      *> second N when there is none; the other one is a space.
      *> Fails if a condition that is false skips the validation of the
      *> whole item (Q gives N), or if the values of the ignored entry
      *> stay in the set (B gives N).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VALWHN2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W-ON PIC X.
       01  STAT.
           05  S-E PIC X VALIDATE-STATUS IS "E" WHEN ERROR
                 ON CONTENT FOR C.
           05  S-N PIC X VALIDATE-STATUS IS "N" WHEN NO ERROR
                 ON CONTENT FOR C.
       01  REC.
           05  C PIC X.
               88  VALUE "A" VALID.
               88  VALUE "B" VALID WHEN W-ON = "Y".
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "N" TO W-ON
           DISPLAY "THE ENTRY OF B IS IGNORED"
           PERFORM THREE-P
           MOVE "Y" TO W-ON
           DISPLAY "BOTH ENTRIES APPLY"
           PERFORM THREE-P
           STOP RUN.
       THREE-P.
           MOVE "A" TO C
           PERFORM CHECK-P
           MOVE "B" TO C
           PERFORM CHECK-P
           MOVE "Q" TO C
           PERFORM CHECK-P.
       CHECK-P.
           MOVE ALL "-" TO STAT
           VALIDATE REC
           DISPLAY C " [" S-E S-N "]".
