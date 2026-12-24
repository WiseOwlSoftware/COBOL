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
      *> The MERGE takes its two files, of one record each, in the
      *> order of the same locale. The second sentence of GR5, that a
      *> locale switch during the statement has no effect, is not
      *> shown: a switch is seen only between two locales that
      *> differ, and the locale-names and the defaults are the
      *> implementor's (§2002:12.2.6.3 GR5, §2002:B.1 item 91).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRTLOC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET LOC-ALPHA FOR ALPHANUMERIC IS LOCALE.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SORT-FILE ASSIGN TO "SORTWK".
           SELECT M1 ASSIGN TO "SRTLOC1.DAT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT M2 ASSIGN TO "SRTLOC2.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       SD  SORT-FILE.
       01  SORT-REC.
           05 SR-KEY  PIC X(2).
       FD  M1.
       01  M1-REC PIC X(2).
       FD  M2.
       01  M2-REC PIC X(2).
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
           OPEN OUTPUT M1
           MOVE "Bc" TO M1-REC
           WRITE M1-REC
           CLOSE M1
           OPEN OUTPUT M2
           MOVE "aA" TO M2-REC
           WRITE M2-REC
           CLOSE M2
           MOVE "N" TO WS-EOF
           MOVE "RIGHT" TO WS-ORDER
           MOVE 0 TO WS-CNT
           MERGE SORT-FILE ON ASCENDING KEY SR-KEY
               COLLATING SEQUENCE IS LOC-ALPHA
               USING M1 M2
               OUTPUT PROCEDURE IS OUT-PROC
           DISPLAY "MERGE ORDER " WS-ORDER
           MOVE WS-CNT TO WS-CNT-E
           DISPLAY "MERGE COUNT " WS-CNT-E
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
