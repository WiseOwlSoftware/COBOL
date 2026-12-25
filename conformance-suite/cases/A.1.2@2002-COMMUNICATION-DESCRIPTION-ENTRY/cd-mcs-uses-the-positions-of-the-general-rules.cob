      *>--- conformance-case
      *> id: cd-mcs-uses-the-positions-of-the-general-rules
      *> rules: [2002-SR-A.1.2.2-5, 2002-SR-A.1.2.2-9,
      *>    2002-SR-A.1.2.2-14, 1985-SR-XIV.2.2.3-5,
      *>    1985-SR-XIV.2.2.3-9, 1985-SR-XIV.2.2.3-14]
      *> accept: [85, 2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:A.1.2.2 SR5, SR9 and SR14 (§1985:XIV.2.2.3 likewise): the
      *> MCS "always references the record according to the data
      *> description defined in" general rule 2 (input), 16 (output) or
      *> 24 (input-output). The three CD entries have no clause, and
      *> each is followed by a record cut at other positions than those
      *> of the general rule. The program puts the names, which no
      *> message control system knows, and the values at the positions
      *> of the general rules:
      *>   input: symbolic queue 1-12, status key 80-81. ENABLE INPUT
      *>     gives 20, a queue that is unknown (§2002:A.1.2.4 Table
      *>     A.1);
      *>   output: destination count 1-4, text length 5-8, status key
      *>     9-10, error key 11, symbolic destination 12-23. SEND gives
      *>     the status 20 and the error key 1, an unknown destination
      *>     (§2002:A.1.2.5 Table A.2);
      *>   input-output: symbolic terminal 15-26, text length 27-30,
      *>     end key 31, status key 32-33. SEND gives 20.
      *> The status keys hold XX and the error key 9 before. A compiler
      *> whose MCS takes the fields of the program's own record, or
      *> does not use an area that only the program describes, leaves
      *> them or stores the codes elsewhere.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDMCSPOS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  M PIC X(5) VALUE "HELLO".
       COMMUNICATION SECTION.
       CD  IC FOR INPUT.
       01  I-REC.
           05 I-A PIC X(5).
           05 I-B PIC X(74).
           05 I-C PIC X(8).
       CD  XC FOR OUTPUT.
       01  X-REC.
           05 X-A PIC X(9).
           05 X-B PIC X(14).
       CD  TC FOR I-O.
       01  T-REC.
           05 T-A PIC X(20).
           05 T-B PIC X(13).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "SUITE-NONE-Q" TO I-REC.
           MOVE "XX000000" TO I-REC (80:8).
           ENABLE INPUT IC.
           DISPLAY "INPUT " I-REC (80:2).
           MOVE "00010005XX9SUITE-NONE-1" TO X-REC.
           SEND XC FROM M WITH EMI.
           DISPLAY "OUTPUT " X-REC (9:3).
           MOVE "991231235959" TO T-REC.
           MOVE "SUITE-NONE-T" TO T-REC (15:12).
           MOVE "0005 XX" TO T-REC (27:7).
           SEND TC FROM M WITH EMI.
           DISPLAY "INPUT-OUTPUT " T-REC (32:2).
           STOP RUN.
