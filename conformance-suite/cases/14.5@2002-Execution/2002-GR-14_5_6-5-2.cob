      *>--- conformance-case
      *> id: 2002-GR-14_5_6-5-2
      *> rules: [2002-GR-14.5.6-5]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.6 5): for a SORT with an alphabet-name associated
      *> with a locale, "category LC_COLLATE in the associated locale
      *> is used for that statement. A locale switch during execution
      *> of a SORT or MERGE statement has no effect on the processing
      *> of that SORT or MERGE statement." The alphabet names no
      *> locale, so it is the current one, the user default. The
      *> input procedure saves it and makes the system default the
      *> current locale; the output procedure takes the saved one
      *> back before it looks at a record. LOCALE-COMPARE in the
      *> first locale then finds no record that comes after its
      *> successor. No locale-name is needed. The two defaults may be
      *> one locale (§2002:B.1 item 91); there the switch changes
      *> nothing and the output is the same. Where they differ, a
      *> compiler that sorts by the locale switched to displays ORDER
      *> WRONG.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRTLSW.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET LOC-SEQ FOR ALPHANUMERIC IS LOCALE.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "srtlsw.srt".
       DATA DIVISION.
       FILE SECTION.
       SD SW.
       01 SW-R PIC X(2).
       WORKING-STORAGE SECTION.
       01 P USAGE POINTER.
       01 EOF-SW PIC X VALUE "N".
       01 ORD-W PIC X(5) VALUE "RIGHT".
       01 PREV PIC X(2) VALUE SPACES.
       01 CNT PIC 9 VALUE 0.
       01 CNT-E PIC Z.
       PROCEDURE DIVISION.
       MAIN-P.
           SORT SW ON ASCENDING KEY SW-R
               COLLATING SEQUENCE IS LOC-SEQ
               INPUT PROCEDURE IS IN-P
               OUTPUT PROCEDURE IS OUT-P
           DISPLAY "ORDER " ORD-W
           MOVE CNT TO CNT-E
           DISPLAY "COUNT " CNT-E
           STOP RUN.
       IN-P.
           MOVE "bB" TO SW-R
           RELEASE SW-R
           MOVE "Aa" TO SW-R
           RELEASE SW-R
           SET P TO LOCALE LC_ALL
           SET LOCALE LC_ALL TO SYSTEM-DEFAULT
           MOVE "zz" TO SW-R
           RELEASE SW-R
           MOVE "aA" TO SW-R
           RELEASE SW-R
           MOVE "Bc" TO SW-R
           RELEASE SW-R.
       OUT-P.
           SET LOCALE LC_ALL TO P
           PERFORM UNTIL EOF-SW = "Y"
               RETURN SW
                   AT END MOVE "Y" TO EOF-SW
                   NOT AT END PERFORM CHECK-P
               END-RETURN
           END-PERFORM.
       CHECK-P.
           ADD 1 TO CNT
           IF CNT > 1 AND
               FUNCTION LOCALE-COMPARE (PREV SW-R) = ">"
               MOVE "WRONG" TO ORD-W
           END-IF
           MOVE SW-R TO PREV.
