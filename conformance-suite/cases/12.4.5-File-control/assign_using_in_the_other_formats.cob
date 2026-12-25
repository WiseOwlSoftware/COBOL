      *>--- conformance-case
      *> id: assign_using_in_the_other_formats
      *> rules: [GR-12.4.5.3-3, 2014-GR-12.4.4.3-3, 2002-GR-12.3.4.3-3,
      *>    SR-12.4.5.2-7, 2014-SR-12.4.4.2-7, 2002-SR-12.3.4.2-7,
      *>    2002-SR-12.3.4.2-8, FMT-12.4.5.1, 2014-FMT-12.4.4.1,
      *>    2002-FMT-12.3.4.1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:12.4.5.3 GR3 b) (§2014:12.4.4.3 GR3 and §2002:12.3.4.3
      *> GR3 the same), under ALL FORMATS: with the USING phrase "the
      *> file connector referenced by file-name-1 is associated with a
      *> physical file identified by the content of the data item
      *> referenced by data-name-1". The indexed file IXF and the
      *> relative file RLF each write one record under one name and
      *> another under a second name; with the first name again they
      *> read the first record, ONE and SIX. The sort-merge file SRT has
      *> the phrase too and sorts: 1, 2. Each data-name is qualified, as
      *> §2002:12.3.4.2 SR8 allows ("Data-name-1 may be qualified"), and
      *> is alphanumeric (SR7). What a content means is the
      *> implementor's (GR4), so no literal names one of these files.
      *> Fails if the phrase or the qualifier is taken only in the entry
      *> of a sequential file, or if an indexed or a relative file has
      *> one fixed name: it then reads TWO or TEN. The control of
      *> assign-using-national-item-indexed, -relative and -sort-merge.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ASGOTHR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IXF ASSIGN USING FNAME OF G1
               ORGANIZATION IS INDEXED
               RECORD KEY IS IX-K.
           SELECT RLF ASSIGN USING FNAME OF G2
               ORGANIZATION IS RELATIVE.
           SELECT SRT ASSIGN USING FNAME OF G3.
       DATA DIVISION.
       FILE SECTION.
       FD IXF.
       01 IX-REC.
          05 IX-K PIC X.
          05 IX-D PIC X(3).
       FD RLF.
       01 RL-REC PIC X(3).
       SD SRT.
       01 SRT-REC.
          05 SRT-K PIC 9.
       WORKING-STORAGE SECTION.
       01 G1.
          05 FNAME PIC X(12).
       01 G2.
          05 FNAME PIC X(12).
       01 G3.
          05 FNAME PIC X(12).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "ASGOI1.DAT" TO FNAME OF G1
           OPEN OUTPUT IXF
           MOVE "1ONE" TO IX-REC
           WRITE IX-REC
           CLOSE IXF
           MOVE "ASGOI2.DAT" TO FNAME OF G1
           OPEN OUTPUT IXF
           MOVE "1TWO" TO IX-REC
           WRITE IX-REC
           CLOSE IXF
           MOVE "ASGOI1.DAT" TO FNAME OF G1
           OPEN INPUT IXF
           READ IXF AT END MOVE "0END" TO IX-REC END-READ
           DISPLAY "INDEXED " IX-D
           CLOSE IXF
           MOVE "ASGOR1.DAT" TO FNAME OF G2
           OPEN OUTPUT RLF
           MOVE "SIX" TO RL-REC
           WRITE RL-REC
           CLOSE RLF
           MOVE "ASGOR2.DAT" TO FNAME OF G2
           OPEN OUTPUT RLF
           MOVE "TEN" TO RL-REC
           WRITE RL-REC
           CLOSE RLF
           MOVE "ASGOR1.DAT" TO FNAME OF G2
           OPEN INPUT RLF
           READ RLF AT END MOVE "END" TO RL-REC END-READ
           DISPLAY "RELATIVE " RL-REC
           CLOSE RLF
           MOVE "ASGOS1.TMP" TO FNAME OF G3
           SORT SRT ON ASCENDING KEY SRT-K
               INPUT PROCEDURE IS PUT-P
               OUTPUT PROCEDURE IS GET-P
           STOP RUN.
       PUT-P.
           MOVE 2 TO SRT-K
           RELEASE SRT-REC
           MOVE 1 TO SRT-K
           RELEASE SRT-REC.
       GET-P.
           PERFORM 2 TIMES
               RETURN SRT AT END MOVE 0 TO SRT-K END-RETURN
               DISPLAY "SORT " SRT-REC
           END-PERFORM.
