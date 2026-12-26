      *>--- conformance-case
      *> id: national_file_key_sequence
      *> rules: [SR-12.4.5.7.3-2, GR-12.4.5.7.4-3,
      *>    2002-SR-12.3.4.6.2-2, 2002-GR-12.3.4.6.3-3,
      *>    2014-SR-12.4.4.6.2-2, 2014-GR-12.4.4.6.3-3,
      *>    2002-SR-12.3.4.5.2-2, 2014-SR-12.4.4.5.2-2,
      *>    SR-12.4.5.6.3-2, FMT-12.4.5.7.2, SR-12.4.5.7.3-7,
      *>    2014-SR-12.4.4.6.2-7, 2002-SR-12.3.4.6.2-6,
      *>    2014-GR-14.9.47.3-32, 2002-GR-14.8.47.3-31, FMT-12.4.5.1]
      *> accept: {from: 2002}
      *> requires: [A.3-41, A.3-42]
      *> source-format: fixed
      *>---
      *> §2014:12.4.4.6.2 SR2: "Alphabet-name-2 shall reference an
      *> alphabet that defines a national collating sequence." NREV
      *> does.
      *> §2014:12.4.4.6.3 GR3: "A national collating sequence
      *> referenced by alphabet-name-2 applies to any record keys of
      *> class national, whether primary or alternate, not specified in
      *> a key-level format of another COLLATING SEQUENCE clause in the
      *> file control entry."
      *> The prime key PK and the alternate key AK take NREV (C, B, A);
      *> DK takes NDIG (2, 3, 1) by its own clause. Each alphabet lists
      *> every character its keys hold, so no native sequence is asked.
      *> Records 1, 2 and 3 have the keys A C 1, B A 2 and C B 3: by PK
      *> 3 2 1, by AK (C, B, A) 1 3 2, by DK (2, 3, 1) 2 3 1. A native
      *> sequence would give 1 2 3 by PK and by DK and 2 3 1 by AK.
      *> START names the first key of each path by equality.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NATKSEQ.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET NREV FOR NATIONAL IS N"C" N"B" N"A"
           ALPHABET NDIG FOR NATIONAL IS N"2" N"3" N"1".
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IXF ASSIGN TO "natkseq.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS PK
               ALTERNATE RECORD KEY IS AK
               ALTERNATE RECORD KEY IS DK
               COLLATING SEQUENCE FOR NATIONAL IS NREV
               COLLATING SEQUENCE OF DK IS NDIG.
       DATA DIVISION.
       FILE SECTION.
       FD  IXF.
       01  IX-REC.
           05  PK   PIC N.
           05  AK   PIC N.
           05  DK   PIC N.
           05  TAG  PIC X.
       WORKING-STORAGE SECTION.
       01  W-TAGS PIC X(3).
       01  W-P    PIC 9.
       01  W-END  PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT IXF
           MOVE N"A" TO PK MOVE N"C" TO AK MOVE N"1" TO DK
           MOVE "1" TO TAG PERFORM PUT-P
           MOVE N"B" TO PK MOVE N"A" TO AK MOVE N"2" TO DK
           MOVE "2" TO TAG PERFORM PUT-P
           MOVE N"C" TO PK MOVE N"B" TO AK MOVE N"3" TO DK
           MOVE "3" TO TAG PERFORM PUT-P
           CLOSE IXF
           OPEN INPUT IXF
           PERFORM WALK-P
           DISPLAY "PRIME " W-TAGS
           MOVE N"C" TO AK
           START IXF KEY IS EQUAL TO AK
               INVALID KEY DISPLAY "NO AK"
           END-START
           PERFORM WALK-P
           DISPLAY "ALTERNATE " W-TAGS
           MOVE N"2" TO DK
           START IXF KEY IS EQUAL TO DK
               INVALID KEY DISPLAY "NO DK"
           END-START
           PERFORM WALK-P
           DISPLAY "KEY-LEVEL " W-TAGS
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
