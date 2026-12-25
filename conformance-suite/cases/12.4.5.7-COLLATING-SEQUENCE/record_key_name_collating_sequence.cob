      *>--- conformance-case
      *> id: record_key_name_collating_sequence
      *> rules: [SR-12.4.5.7.3-5, 2002-SR-12.3.4.6.2-5,
      *>    2014-SR-12.4.4.6.2-5, 2014-FMT-12.4.4.6.1,
      *>    2002-FMT-12.3.4.6.1, FMT-12.4.5.7.2, GR-12.4.5.7.4-6,
      *>    2014-GR-12.4.4.6.3-6, 2002-GR-12.3.4.6.3-6, FMT-14.9.41.2]
      *> accept: {from: 2002}
      *> requires: [A.3-40, A.3-41]
      *> source-format: fixed
      *>---
      *> §2014:12.4.4.6.2 SR5: "Record-key-name-1 shall be a name
      *> specified as a record-key-name in an ALTERNATE RECORD KEY
      *> clause or in a RECORD KEY clause in the file control entry."
      *> RK is the prime key's name and ARK the alternate key's, and
      *> the sequence REV (C, B, A) named for both applies to both.
      *> RK is KB then KA: BA, AB and BC for the records 1, 2 and 3,
      *> which REV puts in the order BC BA AB, 3 1 2. ARK holds B, C
      *> and A: 2 1 3. The sequence A, B, C would give 2 1 3 and 3 1 2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RKNCOLL.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET REV IS "C" "B" "A".
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IXF ASSIGN TO "rkncoll.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS RK SOURCE IS KB KA
               ALTERNATE RECORD KEY IS ARK SOURCE IS KC
               COLLATING SEQUENCE OF RK ARK IS REV.
       DATA DIVISION.
       FILE SECTION.
       FD  IXF.
       01  IX-REC.
           05  TAG  PIC X.
           05  KA   PIC X.
           05  KC   PIC X.
           05  KB   PIC X.
       WORKING-STORAGE SECTION.
       01  W-TAGS PIC X(3).
       01  W-P    PIC 9.
       01  W-END  PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT IXF
           MOVE "1ABB" TO IX-REC PERFORM PUT-P
           MOVE "2BCA" TO IX-REC PERFORM PUT-P
           MOVE "3CAB" TO IX-REC PERFORM PUT-P
           CLOSE IXF
           OPEN INPUT IXF
           PERFORM WALK-P
           DISPLAY "RK " W-TAGS
           MOVE "C" TO KC
           START IXF KEY IS EQUAL TO ARK
               INVALID KEY DISPLAY "NO ARK"
           END-START
           PERFORM WALK-P
           DISPLAY "ARK " W-TAGS
           CLOSE IXF
           STOP RUN.
       PUT-P.
           WRITE IX-REC
               INVALID KEY DISPLAY "INVALID " TAG
           END-WRITE.
       WALK-P.
           MOVE SPACES TO W-TAGS
           MOVE "N" TO W-END
           PERFORM VARYING W-P FROM 1 BY 1 UNTIL W-P > 3
               IF W-END = "N"
                   READ IXF NEXT RECORD
                       AT END MOVE "Y" TO W-END
                       NOT AT END MOVE TAG TO W-TAGS (W-P:1)
                   END-READ
               END-IF
           END-PERFORM.
