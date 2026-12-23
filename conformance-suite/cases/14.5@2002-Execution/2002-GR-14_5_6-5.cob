      *>--- conformance-case
      *> id: 2002-GR-14_5_6-5
      *> rules: [2002-GR-14.5.6-5]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.6 GR5: "For a SORT or MERGE statement specifying
      *> an alphabet-name associated with a locale in the COLLATING
      *> SEQUENCE phrase, category LC_COLLATE in the associated
      *> locale is used for that statement." LOC-ALPHA names no
      *> locale, so its locale is the current one, whose order the
      *> environment sets; the portable consequence is that the
      *> records come back in the order of that same locale, which
      *> LOCALE-COMPARE (§2002:15.40.3 GR3, GR4) reads. The keys mix
      *> the cases, so that a cultural ordering and a
      *> character-by-character one differ. The program collating
      *> sequence is native and takes no part. A compiler that sorts
      *> by it prints ORDER WRONG in every locale whose order is not
      *> the native one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRTLOC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET LOC-ALPHA FOR ALPHANUMERIC IS LOCALE.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SORT-FILE ASSIGN TO "SORTWK".
       DATA DIVISION.
       FILE SECTION.
       SD  SORT-FILE.
       01  SORT-REC.
           05 SR-KEY  PIC X(2).
       WORKING-STORAGE SECTION.
       01  WS-EOF   PIC X VALUE "N".
       01  WS-ORDER PIC X(5) VALUE "RIGHT".
       01  WS-PREV  PIC X(2) VALUE SPACES.
       01  WS-CNT   PIC 9 VALUE 0.
       01  WS-CNT-E PIC Z.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SORT SORT-FILE ON ASCENDING KEY SR-KEY
               COLLATING SEQUENCE IS LOC-ALPHA
               INPUT PROCEDURE IS IN-PROC
               OUTPUT PROCEDURE IS OUT-PROC
           DISPLAY "ORDER " WS-ORDER
           MOVE WS-CNT TO WS-CNT-E
           DISPLAY "COUNT " WS-CNT-E
           STOP RUN.
       IN-PROC.
           MOVE "bB" TO SORT-REC
           RELEASE SORT-REC
           MOVE "Aa" TO SORT-REC
           RELEASE SORT-REC
           MOVE "zz" TO SORT-REC
           RELEASE SORT-REC
           MOVE "aA" TO SORT-REC
           RELEASE SORT-REC
           MOVE "Bc" TO SORT-REC
           RELEASE SORT-REC.
       OUT-PROC.
           PERFORM UNTIL WS-EOF = "Y"
               RETURN SORT-FILE
                   AT END
                       MOVE "Y" TO WS-EOF
                   NOT AT END
                       ADD 1 TO WS-CNT
                       IF WS-CNT > 1
                          AND FUNCTION LOCALE-COMPARE
                                  (WS-PREV SR-KEY) = ">"
                           MOVE "WRONG" TO WS-ORDER
                       END-IF
                       MOVE SR-KEY TO WS-PREV
               END-RETURN
           END-PERFORM.
