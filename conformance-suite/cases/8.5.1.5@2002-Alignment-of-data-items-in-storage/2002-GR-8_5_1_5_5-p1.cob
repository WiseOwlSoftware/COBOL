      *>--- conformance-case
      *> id: 2002-GR-8_5_1_5_5-p1
      *> rules: [2002-GR-8.5.1.5.5-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.5.1.5.5 p1 (Alignment of data items in storage). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the review pass of the
      *> suite-2002 stage 1 (kb/Work PB7257), its verdict on the earlier
      *> test WRONG: Alignment of strongly-typed group items is at a
      *> natural alphanumeric character boundary: after 1-byte G-PAD,
      *> the 5-byte typed group follows, so 6 bytes; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. ALNSTG.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01  T-REC TYPEDEF STRONG.
000600     05  T-A PIC X(3).
000700     05  T-B PIC 9(2).
000800 01  T-OUT TYPEDEF STRONG.
000900     05  O-PAD PIC X.
001000     05  O-REC TYPE T-REC.
001100 01  G TYPE T-OUT.
001200 01  W-LEN PIC ZZ9.
001300 PROCEDURE DIVISION.
001400 MAIN-PARA.
001500     MOVE FUNCTION BYTE-LENGTH(G) TO W-LEN
001600     DISPLAY W-LEN
001700     STOP RUN.
