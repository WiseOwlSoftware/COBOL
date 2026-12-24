      *>--- conformance-case
      *> id: suite14_sort_by_a_locale_switched_during_it
      *> rules: [GR-14.6.6-5, 2002-GR-14.5.6-5, 2014-GR-14.6.6-5]
      *> accept: {from: 2002}
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2014:14.6.6 GR5: "For a SORT or MERGE statement specifying
      *> an alphabet-name associated with a locale in the COLLATING
      *> SEQUENCE phrase, category LC_COLLATE in the associated locale
      *> is used for that statement. A locale switch during execution
      *> of a SORT or MERGE statement has no effect on the processing
      *> of that SORT or MERGE statement."
      *> The order that a locale gives two different values is the
      *> implementor's, so the keys are equal, which they are in every
      *> locale. With DUPLICATES the records of equal keys come back
      *> in the order of their release (§2014:14.9.36.3 GR3). The
      *> locale is switched between two RELEASE statements and between
      *> two RETURN statements, and neither switch changes that order
      *> or the number of records.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14SRTLC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET LOC-ALPHA FOR ALPHANUMERIC IS LOCALE.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SORT-FILE ASSIGN TO "SORTWK".
       DATA DIVISION.
       FILE SECTION.
       SD SORT-FILE.
       01 SORT-REC.
          05 SR-KEY PIC X(2).
          05 SR-TAG PIC X(6).
       WORKING-STORAGE SECTION.
       01 AT-END-SEEN PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           SORT SORT-FILE ON ASCENDING KEY SR-KEY
               WITH DUPLICATES IN ORDER
               COLLATING SEQUENCE IS LOC-ALPHA
               INPUT PROCEDURE IS IN-PROC
               OUTPUT PROCEDURE IS OUT-PROC
           DISPLAY "SORTED"
           STOP RUN.
       IN-PROC.
           MOVE "KK" TO SR-KEY
           MOVE "FIRST" TO SR-TAG
           RELEASE SORT-REC
           SET LOCALE LC_COLLATE TO SYSTEM-DEFAULT
           MOVE "KK" TO SR-KEY
           MOVE "SECOND" TO SR-TAG
           RELEASE SORT-REC
           MOVE "KK" TO SR-KEY
           MOVE "THIRD" TO SR-TAG
           RELEASE SORT-REC.
       OUT-PROC.
           PERFORM UNTIL AT-END-SEEN = "Y"
               RETURN SORT-FILE
                   AT END
                       MOVE "Y" TO AT-END-SEEN
                   NOT AT END
                       DISPLAY SR-TAG
                       SET LOCALE LC_COLLATE TO USER-DEFAULT
               END-RETURN
           END-PERFORM.
