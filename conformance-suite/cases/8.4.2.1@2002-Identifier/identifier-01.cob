      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb5603-send-identifier-formats
      *> rules: [2002-GR-8.4.2.1.3-1, 2002-SR-8.4.2.4.2-2, 2002-SR-8.4.2.5.2-1, 2002-GR-8.4.2.5.3-1, 2002-GR-8.4.2.5.3-6, 2002-GR-8.4.2.5.3-7]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> kb/Work PB5603 - the SEND statement (ISO/IEC 1989:2002 A.2.6)
      *> writes identifier-1, identifier-2 and identifier-3, and an
      *> identifier has a function-identifier format and an inline
      *> method invocation format (8.4.2.1.1 Format 1 and Format 4).
      *> "Inline method invocation references a temporary data item
      *> returned from invocation of a method" (8.4.2.4), "with the same
      *> class, category, and content" (8.4.2.4.3 GR1). FROM took no
      *> inline invocation and WITH and ADVANCING took neither format,
      *> so each SEND below was a parse error. Every leg can fail:
      *> - SEND 1, FROM OB :: "GETX": a portion of a message (A.2.6.3
      *>   GR6) of the three leftmost characters "ABC" (GR3);
      *> - SEND 2, FROM OU AS RQ5603C :: "GETY": OU holds the object
      *>   through a UNIVERSAL view (8.4.2.5.3 GR7) and the inline
      *>   receiver is a class view (SR1, GR1) returning "DEF". WITH
      *>   OB AS RQ5603I :: "GETI" is identifier-2 through an interface
      *>   view (GR6); GETI returns a PIC 9 holding 2, the end of
      *>   message indicator (Table A.3), so the message ABCDEF is
      *>   complete. AFTER ADVANCING FUNCTION MOD (5 3) LINES is an
      *>   integer function as identifier-3 (A.2.6.2 SR4; 8.4.2.2.2 SR9
      *>   bars only a numeric one), which this MCS ignores (GR12);
      *> - SEND 3, FROM FUNCTION UPPER-CASE ("ghi") WITH EMI BEFORE
      *>   ADVANCING OB :: "GETN" LINES: identifier-3 is an inline
      *>   invocation returning a PIC 99 integer; the message is GHI.
      *> Each status key is 00 (Table A.1). RECEIVE takes the two
      *> messages in order, their text lengths 6 and 3 (A.2.5.3).
      *> At --std 85 an integer function-identifier stands only in an
      *> arithmetic expression (the 1989 amendment, kb/Work PB5108).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5603G.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS RQ5603C
           INTERFACE RQ5603I.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT MCS-DEFS ASSIGN TO "mcs.json".
       DATA DIVISION.
       FILE SECTION.
       FD  MCS-DEFS.
       01  DEFS-REC PIC X(60).
       WORKING-STORAGE SECTION.
       01  OB USAGE OBJECT REFERENCE RQ5603C.
       01  OU USAGE OBJECT REFERENCE.
       01  W  PIC X(10).
       COMMUNICATION SECTION.
       CD  CIN FOR INPUT
           SYMBOLIC QUEUE IS IN-Q
           SYMBOLIC SUB-QUEUE-1 IS IN-S1
           SYMBOLIC SUB-QUEUE-2 IS IN-S2
           SYMBOLIC SUB-QUEUE-3 IS IN-S3
           MESSAGE DATE IS IN-DATE
           MESSAGE TIME IS IN-TIME
           SYMBOLIC SOURCE IS IN-SRC
           TEXT LENGTH IS IN-LEN
           END KEY IS IN-END
           STATUS KEY IS IN-STAT
           MESSAGE COUNT IS IN-CNT.
       CD  COUT FOR OUTPUT
           DESTINATION COUNT IS OUT-CNT
           TEXT LENGTH IS OUT-LEN
           STATUS KEY IS OUT-STAT
           DESTINATION TABLE OCCURS 1 TIMES
           ERROR KEY IS OUT-ERR
           SYMBOLIC DESTINATION IS OUT-DEST.
       PROCEDURE DIVISION.
       SEED-MCS.
           OPEN OUTPUT MCS-DEFS.
           MOVE "{""queues"":[{""name"":""HOLD""}],"
               TO DEFS-REC.
           WRITE DEFS-REC.
           MOVE """destinations"":[{""name"":""LOOP"","
               TO DEFS-REC.
           WRITE DEFS-REC.
           MOVE """deliverTo"":""HOLD""}]}"
               TO DEFS-REC.
           WRITE DEFS-REC.
           CLOSE MCS-DEFS.
       MAIN-PARA.
           INVOKE RQ5603C "NEW" RETURNING OB.
           SET OU TO OB AS UNIVERSAL.
           MOVE "HOLD" TO IN-Q.
           MOVE SPACES TO IN-S1 IN-S2 IN-S3.
           MOVE 1 TO OUT-CNT.
           MOVE "LOOP" TO OUT-DEST (1).
           MOVE 3 TO OUT-LEN.
           SEND COUT FROM OB :: "GETX".
           DISPLAY "S1 " OUT-STAT.
           SEND COUT FROM OU AS RQ5603C :: "GETY"
               WITH OB AS RQ5603I :: "GETI"
               AFTER ADVANCING FUNCTION MOD (5 3) LINES.
           DISPLAY "S2 " OUT-STAT.
           SEND COUT FROM FUNCTION UPPER-CASE ("ghi") WITH EMI
               BEFORE ADVANCING OB :: "GETN" LINES.
           DISPLAY "S3 " OUT-STAT.
           PERFORM 2 TIMES
               MOVE SPACES TO W
               RECEIVE CIN MESSAGE INTO W
                   NO DATA DISPLAY "NO DATA"
                   WITH DATA DISPLAY "MESSAGE " IN-LEN " [" W "]"
               END-RECEIVE
           END-PERFORM.
           GOBACK.
       END PROGRAM PB5603G.

       IDENTIFICATION DIVISION.
       INTERFACE-ID. RQ5603I.
       PROCEDURE DIVISION.
       METHOD-ID. GETI.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-I PIC 9.
       PROCEDURE DIVISION RETURNING LK-I.
       END METHOD GETI.
       END INTERFACE RQ5603I.

       IDENTIFICATION DIVISION.
       CLASS-ID. RQ5603C INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE RQ5603I.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS RQ5603I.
       PROCEDURE DIVISION.
       METHOD-ID. GETX.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-X PIC X(10).
       PROCEDURE DIVISION RETURNING LK-X.
           MOVE "ABC" TO LK-X.
       END METHOD GETX.
       METHOD-ID. GETY.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-Y PIC X(10).
       PROCEDURE DIVISION RETURNING LK-Y.
           MOVE "DEF" TO LK-Y.
       END METHOD GETY.
       METHOD-ID. GETI.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-I PIC 9.
       PROCEDURE DIVISION RETURNING LK-I.
           MOVE 2 TO LK-I.
       END METHOD GETI.
       METHOD-ID. GETN.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-N PIC 99.
       PROCEDURE DIVISION RETURNING LK-N.
           MOVE 3 TO LK-N.
       END METHOD GETN.
       END OBJECT.
       END CLASS RQ5603C.
      *>--- test
      *> id: g2idf02_address_identifier_formats
      *> rules: [2002-SR-8.4.2.1.2-10]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:8.4.2.1.2 SR10 - "Address-identifiers are defined by
      *> 8.4.2.11, Data-address-identifier and 8.4.2.12,
      *> Program-address-identifier." Format 9 has both arms; each is
      *> written below as a sending operand (both are barred as
      *> receiving operands, §2002:8.4.2.11.2 SR5,
      *> §2002:8.4.2.12.2 SR4).
      *> Data-address-identifier (§2002:8.4.2.11.3 GR1: "a unique data
      *> item of class pointer and category data-pointer that contains
      *> the address of identifier-1"):
      *>   P1, P2 both ADDRESS OF X1 -> equal          "DA-EQ"
      *>   P3 = ADDRESS OF Y1        -> differs from P1 "DA-NE"
      *>   BASED L1 set to P1 shows X1's content       "L1=ABCD"
      *> Program-address-identifier (§2002:8.4.2.12.3 GR1 a/b: the
      *> program named by the literal or by the identifier's content):
      *>   SET PP TO ADDRESS OF PROGRAM "G2IDF02S", CALL PP "IN-SUB"
      *>   SET PP TO ADDRESS OF PROGRAM PN (PN = "G2IDF02S"), CALL PP
      *>                                                  "IN-SUB"
      *>   PP is not NULL                                 "PP-SET"
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2IDF02.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X1 PIC X(4) VALUE "ABCD".
       01  Y1 PIC X(4) VALUE "WXYZ".
       01  P1 USAGE POINTER.
       01  P2 USAGE POINTER.
       01  P3 USAGE POINTER.
       01  PP USAGE PROGRAM-POINTER.
       01  PN PIC X(8) VALUE "G2IDF02S".
       01  L1 PIC X(4) BASED.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET P1 TO ADDRESS OF X1.
           SET P2 TO ADDRESS OF X1.
           SET P3 TO ADDRESS OF Y1.
           IF P1 = P2
               DISPLAY "DA-EQ"
           ELSE
               DISPLAY "DA-NOT-EQ"
           END-IF.
           IF P1 = P3
               DISPLAY "DA-SAME"
           ELSE
               DISPLAY "DA-NE"
           END-IF.
           SET ADDRESS OF L1 TO P1.
           DISPLAY "L1=" L1.
           SET PP TO ADDRESS OF PROGRAM "G2IDF02S".
           CALL PP.
           SET PP TO ADDRESS OF PROGRAM PN.
           CALL PP.
           IF PP = NULL
               DISPLAY "PP-NULL"
           ELSE
               DISPLAY "PP-SET"
           END-IF.
           GOBACK.
       END PROGRAM G2IDF02.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2IDF02S.
       PROCEDURE DIVISION.
           DISPLAY "IN-SUB".
           EXIT PROGRAM.
       END PROGRAM G2IDF02S.
      *>--- test
      *> id: g2idf01_function_identifier_sending
      *> rules: [2002-SR-8.4.2.1.2-2]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:8.4.2.1.2 SR2 - "Function-identifier-1 is defined by
      *> 8.4.2.2, Function-identifier": Format 1 makes a
      *> function-identifier an identifier, so it stands wherever an
      *> identifier is permitted that is not a receiving operand
      *> (§2002:8.4.2.2.2 SR1 "A function-identifier shall not be
      *> specified as a receiving operand"). Its value is the temporary
      *> item the function returns (§2002:8.4.2.2.3 GR1).
      *> Each leg puts FUNCTION UPPER-CASE / LOWER-CASE in a SENDING
      *> identifier position and can fail by refusing the form or by
      *> using the argument rather than the function result:
      *>   WRITE ... FROM  UPPER-CASE("abcdefgh") -> "WRITE-FROM=ABCDEFGH"
      *>   INITIALIZE ... REPLACING ALPHANUMERIC BY  -> "INIT-BY=ABCDEFGH"
      *>   INSPECT <fn> TALLYING for "C" then "D": the upper-cased
      *>     value holds one of each, the lower-case argument none
      *>                                            -> "INSPECT-TALLY=002"
      *>   RELEASE ... FROM LOWER-CASE("ABCDEFGH")  -> "RELEASE-FROM=abcdefgh"
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2IDF01.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "G2IDF01A.DAT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT SF ASSIGN TO "G2IDF01S.TMP".
           SELECT OF1 ASSIGN TO "G2IDF01B.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  FREC PIC X(8).
       SD  SF.
       01  SREC PIC X(8).
       FD  OF1.
       01  OREC PIC X(8).
       WORKING-STORAGE SECTION.
       01  A   PIC X(8) VALUE "abcdefgh".
       01  T   PIC X(8).
       01  CNT PIC 9(3) VALUE 0.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F.
           WRITE FREC FROM FUNCTION UPPER-CASE(A).
           CLOSE F.
           OPEN INPUT F.
           READ F INTO T.
           CLOSE F.
           DISPLAY "WRITE-FROM=" T.
           MOVE SPACES TO T.
           INITIALIZE T REPLACING ALPHANUMERIC BY
               FUNCTION UPPER-CASE(A).
           DISPLAY "INIT-BY=" T.
           MOVE 0 TO CNT.
           INSPECT FUNCTION UPPER-CASE(A) TALLYING CNT FOR ALL "C".
           INSPECT FUNCTION UPPER-CASE(A) TALLYING CNT FOR ALL "D".
           DISPLAY "INSPECT-TALLY=" CNT.
           SORT SF ASCENDING KEY SREC
               INPUT PROCEDURE IS FEED-SORT
               GIVING OF1.
           OPEN INPUT OF1.
           READ OF1 INTO T.
           CLOSE OF1.
           DISPLAY "RELEASE-FROM=" T.
           GOBACK.
       FEED-SORT.
           RELEASE SREC FROM FUNCTION LOWER-CASE("ABCDEFGH").
       END PROGRAM G2IDF01.
