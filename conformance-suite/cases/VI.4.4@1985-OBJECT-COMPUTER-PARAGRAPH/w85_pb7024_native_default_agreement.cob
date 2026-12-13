      *>--- conformance-case
      *> id: w85_pb7024_native_default_agreement
      *> rules: [1985-GR-VI.4.4.4-6]
      *> accept: [85]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7024: the native default decides relations and SORT
      *> keys exactly as the native sequence named does. W85NDA has no
      *> PROGRAM COLLATING SEQUENCE clause, so "the program collating
      *> sequence is the native collating sequence" (§1985:VI.4.4.4
      *> GR6).
      *>   SORT-AGREE: SORT of B A with no phrase (the program
      *>   sequence, §1985:VI.4.4.4 GR8) and SORT with COLLATING
      *>   SEQUENCE IS NAT, NAT IS NATIVE (§1985:VI.4.5.4 GR4b), return
      *>   the same first key, whatever the native order is.
      *>   REL-AGREE: the relation A < B (§1985:VI.4.4.4 GR7a, the
      *>   program sequence) agrees with that native SORT's order.
      *> Neither line shows which key comes first: each states that
      *> two readings of the native sequence agree.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W85NDA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET NAT IS NATIVE.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SFILE ASSIGN TO "W85NDAWK".
       DATA DIVISION.
       FILE SECTION.
       SD  SFILE.
       01  SREC.
           05  SKEY PIC X.
       WORKING-STORAGE SECTION.
       01  WA PIC X VALUE "A".
       01  WB PIC X VALUE "B".
       01  F1 PIC X VALUE SPACE.
       01  F2 PIC X VALUE SPACE.
       01  FIRST-KEY PIC X VALUE SPACE.
       01  GOT-ONE PIC X VALUE "N".
       01  EOF-FLAG PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-SEC SECTION.
       MAIN-PARA.
           SORT SFILE ON ASCENDING KEY SKEY
               INPUT PROCEDURE IS IN-PROC
               OUTPUT PROCEDURE IS OUT-PROC.
           MOVE FIRST-KEY TO F1.
           SORT SFILE ON ASCENDING KEY SKEY
               COLLATING SEQUENCE IS NAT
               INPUT PROCEDURE IS IN-PROC
               OUTPUT PROCEDURE IS OUT-PROC.
           MOVE FIRST-KEY TO F2.
           IF F1 = F2
               DISPLAY "SORT-AGREE YES"
           ELSE
               DISPLAY "SORT-AGREE NO".
           IF (WA < WB AND F2 = "A") OR (WB < WA AND F2 = "B")
               DISPLAY "REL-AGREE YES"
           ELSE
               DISPLAY "REL-AGREE NO".
           STOP RUN.
       IN-PROC SECTION.
       IN-PARA.
           MOVE "B" TO SKEY.
           RELEASE SREC.
           MOVE "A" TO SKEY.
           RELEASE SREC.
       OUT-PROC SECTION.
       OUT-PARA.
           MOVE "N" TO GOT-ONE.
           MOVE "N" TO EOF-FLAG.
           PERFORM RET-PARA UNTIL EOF-FLAG = "Y".
           GO TO OUT-EXIT.
       RET-PARA.
           RETURN SFILE AT END MOVE "Y" TO EOF-FLAG.
           IF EOF-FLAG = "N" AND GOT-ONE = "N"
               MOVE SKEY TO FIRST-KEY
               MOVE "Y" TO GOT-ONE.
       OUT-EXIT.
           EXIT.
       END PROGRAM W85NDA.
