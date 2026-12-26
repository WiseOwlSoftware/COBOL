      *>--- conformance-case
      *> id: entries_with_the_organization_word_alone
      *> rules: [FMT-12.4.5.1, 2014-FMT-12.4.4.1, 2002-FMT-12.3.4.1]
      *> accept: {from: 2002}
      *> requires: [A.4.7]
      *> source-format: fixed
      *>---
      *> §2023:12.4.5.1 (§2014:12.4.4.1 and §2002:12.3.4.1 the same).
      *> The words ORGANIZATION IS stand in brackets in formats 1, 2 and
      *> 4, so INDEXED, RELATIVE and, in the entry of a sort-merge file,
      *> SEQUENTIAL may be written alone. In RESERVE integer-1 neither
      *> AREA nor AREAS is required, and LOCK ON RECORDS may be written
      *> without MULTIPLE. In the SHARING clause WITH and OTHER are not
      *> underlined: SHARING NO and SHARING ALL are written. Each file
      *> gives back what was written to it, and the sort returns 1, 2,
      *> 3. Fails if ORGANIZATION, AREA, AREAS, MULTIPLE, WITH or OTHER
      *> is asked for.
      *> The entry of SQF (format 3) leaves out each optional word: TO,
      *> ORGANIZATION IS, MODE IS of ACCESS, FILE and IS of STATUS, MODE
      *> IS and WITH of LOCK, and AREAS; that of SRT (format 4) TO.
      *> The entry of SQ2 (format 3) has LOCK ON RECORDS, the second
      *> word of the choice, in the format that has no MULTIPLE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ORGALON.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IXF ASSIGN "ORGALI.DAT"
               INDEXED
               RECORD KEY IS IX-K
               RESERVE 2
               SHARING NO.
           SELECT RLF ASSIGN "ORGALR.DAT"
               RELATIVE
               LOCK MODE IS AUTOMATIC WITH LOCK ON RECORDS
               SHARING ALL.
           SELECT SQF ASSIGN "ORGALQ.DAT"
               SEQUENTIAL
               ACCESS SEQUENTIAL
               STATUS SQ-ST
               LOCK AUTOMATIC LOCK ON RECORD
               RESERVE 2.
           SELECT SQ2 ASSIGN "ORGAL2.DAT"
               ORGANIZATION IS SEQUENTIAL
               LOCK MODE IS AUTOMATIC WITH LOCK ON RECORDS.
           SELECT SRT ASSIGN "ORGALS.TMP"
               SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD IXF.
       01 IX-REC.
          05 IX-K PIC X.
          05 IX-D PIC X(3).
       FD RLF.
       01 RL-REC PIC X(3).
       FD SQF.
       01 SQ-REC PIC X(3).
       FD SQ2.
       01 S2-REC PIC X(3).
       SD SRT.
       01 SRT-REC.
          05 SRT-K PIC 9.
       WORKING-STORAGE SECTION.
       01 SQ-ST PIC XX VALUE "--".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT IXF
           MOVE "1ONE" TO IX-REC
           WRITE IX-REC
           CLOSE IXF
           OPEN INPUT IXF
           MOVE SPACES TO IX-D
           READ IXF AT END MOVE "END" TO IX-D END-READ
           DISPLAY "INDEXED " IX-D
           CLOSE IXF
           OPEN OUTPUT RLF
           MOVE "SIX" TO RL-REC
           WRITE RL-REC
           CLOSE RLF
           OPEN INPUT RLF
           MOVE SPACES TO RL-REC
           READ RLF AT END MOVE "END" TO RL-REC END-READ
           DISPLAY "RELATIVE " RL-REC
           CLOSE RLF
           OPEN OUTPUT SQF
           MOVE "TEN" TO SQ-REC
           WRITE SQ-REC
           CLOSE SQF
           OPEN INPUT SQF
           MOVE SPACES TO SQ-REC
           READ SQF
           DISPLAY "SEQUENTIAL " SQ-REC " " SQ-ST
           CLOSE SQF
           OPEN OUTPUT SQ2
           MOVE "TWO" TO S2-REC
           WRITE S2-REC
           CLOSE SQ2
           OPEN INPUT SQ2
           MOVE SPACES TO S2-REC
           READ SQ2
           DISPLAY "LOCK ON RECORDS " S2-REC
           CLOSE SQ2
           SORT SRT ON ASCENDING KEY SRT-K
               INPUT PROCEDURE IS PUT-P
               OUTPUT PROCEDURE IS GET-P
           STOP RUN.
       PUT-P.
           MOVE 3 TO SRT-K
           RELEASE SRT-REC
           MOVE 1 TO SRT-K
           RELEASE SRT-REC
           MOVE 2 TO SRT-K
           RELEASE SRT-REC.
       GET-P.
           PERFORM 3 TIMES
               RETURN SRT AT END MOVE 0 TO SRT-K END-RETURN
               DISPLAY "SORT " SRT-REC
           END-PERFORM.
