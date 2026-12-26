      *>--- conformance-case
      *> id: suite14_dynamic_length_structure_round_trip
      *> rules: [GR-12.3.7.4-18, GR-12.3.7.4-19, GR-8.3.2.2.8-p1,
      *>    GR-8.5.1.10.2-p1, 2014-GR-12.3.6.3-18,
      *>    2014-GR-8.3.1.1.1.8-p1, 2014-GR-8.5.1.7.1-p1,
      *>    2014-FMT-12.3.6.1, 2014-GR-12.3.6.3-19,
      *>    2014-GR-8.3.1.1.1-p2]
      *> accept: {from: 2014}
      *> requires: [A.4.5]
      *> source-format: fixed
      *>---
      *> DYNAMIC LENGTH STRUCTURE (§2014:12.3.6.3 GR18 and GR19,
      *> §2023:12.3.7.4 GR18 and GR19). Each item is written to a file in
      *> the form its structure names, with a length field, a delimiter
      *> or both, and is read back with its content and its length. The
      *> bytes of the length field are the implementor's and are not
      *> shown.
      *> §2014:8.3.1.1.1 p2 lists the types of user-defined words.
      *> DS-DELIM is a dynamic-length-structure-name: the program
      *> declares and uses it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14DLSR.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER.
           PROGRAM COLLATING SEQUENCE IS SUITE-SEQUENCE.
       SPECIAL-NAMES.
           ALPHABET SUITE-SEQUENCE IS STANDARD-1
           DYNAMIC LENGTH STRUCTURE DS-DELIM IS DELIMITED
           DYNAMIC LENGTH STRUCTURE DS-SHORT IS SHORT PREFIXED
           DYNAMIC LENGTH STRUCTURE DS-BOTH IS DELIMITED PREFIXED
           DYNAMIC LENGTH STRUCTURE DS-SIGNED IS SIGNED PREFIXED
           DYNAMIC LENGTH STRUCTURE DS-SSHORT IS SIGNED SHORT PREFIXED.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT TYPED-FILE ASSIGN TO "s14dlsr.seq"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD TYPED-FILE.
       01 TR.
          05 TK PIC X(2).
          05 TA PIC X DYNAMIC LENGTH DS-DELIM.
          05 TB PIC X DYNAMIC LENGTH DS-SHORT.
          05 TC PIC X DYNAMIC LENGTH DS-BOTH.
          05 TD PIC X DYNAMIC LENGTH DS-SIGNED.
          05 TE PIC X DYNAMIC LENGTH.
          05 TG PIC X DYNAMIC LENGTH DS-SSHORT.
          05 TZ PIC X(1).
       WORKING-STORAGE SECTION.
       01  FN-LENGTH-E1 PIC ZZZZZZZZ9.
       01  FN-LENGTH-E2 PIC ZZZZZZZZ9.
       01  FN-LENGTH-E3 PIC ZZZZZZZZ9.
       01  FN-LENGTH-E4 PIC ZZZZZZZZ9.
       01  FN-LENGTH-E5 PIC ZZZZZZZZ9.
       01  FN-LENGTH-E6 PIC ZZZZZZZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT TYPED-FILE.
           MOVE "KK" TO TK.
           MOVE "AB" TO TA.
           MOVE "CDE" TO TB.
           MOVE "F" TO TC.
           MOVE "GH" TO TD.
           MOVE "IJK" TO TE.
           MOVE "L" TO TG.
           MOVE "Z" TO TZ.
           WRITE TR.
           MOVE "YY" TO TK.
           MOVE "" TO TA TB TC TD TE TG.
           MOVE "W" TO TZ.
           WRITE TR.
           CLOSE TYPED-FILE.
           OPEN INPUT TYPED-FILE.
           MOVE "ZZ" TO TK.
           MOVE "QQQQQQ" TO TA TB TC TD TE TG.
           MOVE "?" TO TZ.
           PERFORM 2 TIMES
               READ TYPED-FILE
                   AT END DISPLAY "END"
                   NOT AT END PERFORM SHOW-TYPED
               END-READ
           END-PERFORM.
           CLOSE TYPED-FILE.
           STOP RUN.
       SHOW-TYPED.
           MOVE FUNCTION LENGTH (TA) TO FN-LENGTH-E1
           MOVE FUNCTION LENGTH (TB) TO FN-LENGTH-E2
           MOVE FUNCTION LENGTH (TC) TO FN-LENGTH-E3
           MOVE FUNCTION LENGTH (TD) TO FN-LENGTH-E4
           MOVE FUNCTION LENGTH (TE) TO FN-LENGTH-E5
           MOVE FUNCTION LENGTH (TG) TO FN-LENGTH-E6
           DISPLAY TK "[" TA "][" TB "][" TC "][" TD "][" TE "]["
               TG "]" TZ " " FN-LENGTH-E1 "/"
               FN-LENGTH-E2 "/" FN-LENGTH-E3 "/"
               FN-LENGTH-E4 "/" FN-LENGTH-E5 "/"
               FN-LENGTH-E6.
