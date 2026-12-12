      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g2002-call-as-nested
      *> rules: [2002-SR-14.8.4.2-13]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:14.8.4.2 SR13 - "If the NESTED phrase is specified, literal-1
      *> shall be specified. Literal-1 shall be the same as the program-name
      *> specified in a PROGRAM-ID paragraph of a common program as specified
      *> in 8.4.5.2, Scope of program-names, or of a program that is directly
      *> contained in the calling program." Format 3 (program-prototype).
      *> EXPECTED VALUES, DERIVED FROM THE 2002 RULES:
      *>  1. G2CAL03 calls G2CAL03D, directly contained in it (SR13 second
      *>     arm). GR6: that program gives the called program's
      *>     characteristics. N BY CONTENT is passed as 0005, M BY REFERENCE
      *>     as MMMM: "D GOT 0005 MMMM".
      *>  2. G2CAL03D calls G2CAL03C, a COMMON program directly contained in
      *>     G2CAL03, which contains G2CAL03D: §2002:8.4.5.2 SR2 lets it
      *>     be referenced there (SR13 first arm): "C GOT 0042".
      *>  3. D's ADD 1 TO P does not reach N (BY CONTENT), its MOVE reaches M
      *>     (BY REFERENCE): "N=0005 M=DDDD".
      *>  4. G2CAL03 calls the directly contained common program with a BY
      *>     CONTENT arithmetic-expression-1, a Format 3 operand:
      *>     "C GOT 0006".
      *> A leg fails if a permitted AS NESTED target is refused or called
      *> with the wrong values. The refusals are g2002-call-as-nested-identifier
      *> (sentence 1) and g2002-call-as-nested-scope (sentence 2).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CAL03.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(4) VALUE 5.
       01 M PIC X(4) VALUE "MMMM".
       PROCEDURE DIVISION.
       MAIN.
           CALL "G2CAL03D" AS NESTED USING BY CONTENT N BY REFERENCE M
           DISPLAY "N=" N " M=" M
           CALL "G2CAL03C" AS NESTED USING BY CONTENT (N + 1)
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CAL03C IS COMMON PROGRAM.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P PIC 9(4).
       PROCEDURE DIVISION USING P.
       MAIN.
           DISPLAY "C GOT " P
           GOBACK.
       END PROGRAM G2CAL03C.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CAL03D.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P PIC 9(4).
       01 Q PIC X(4).
       PROCEDURE DIVISION USING P Q.
       MAIN.
           DISPLAY "D GOT " P " " Q
           ADD 1 TO P
           MOVE "DDDD" TO Q
           CALL "G2CAL03C" AS NESTED USING BY CONTENT 42
           GOBACK.
       END PROGRAM G2CAL03D.
       END PROGRAM G2CAL03.
      *>--- test
      *> id: g2002-call-as-nested-identifier
      *> rules: [2002-SR-14.8.4.2-13]
      *> portable: unverified
      *>---
      *> §2002:14.8.4.2 SR13 sentence 1 - "If the NESTED phrase is
      *> specified, literal-1 shall be specified." CALL identifier-1 AS
      *> NESTED violates it, though PN holds the name of a contained program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CAL04.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PN PIC X(8) VALUE "G2CAL04I".
       PROCEDURE DIVISION.
       MAIN.
           CALL PN AS NESTED
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CAL04I.
       PROCEDURE DIVISION.
       MAIN.
           GOBACK.
       END PROGRAM G2CAL04I.
       END PROGRAM G2CAL04.
      *>--- test
      *> id: g2002-call-as-nested-scope
      *> rules: [2002-SR-14.8.4.2-13]
      *> portable: unverified
      *>---
      *> §2002:14.8.4.2 SR13 sentence 2 - literal-1 shall name "a common
      *> program as specified in 8.4.5.2" or "a program that is directly
      *> contained in the calling program". G2CAL05B is neither for its
      *> sibling G2CAL05A: not common, and contained in G2CAL05, not in
      *> G2CAL05A (§2002:8.4.5.2 SR1). The first CALL (G2CAL05 calling its
      *> directly contained G2CAL05A) is legal; the refusal is at the CALL
      *> inside G2CAL05A.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CAL05.
       PROCEDURE DIVISION.
       MAIN.
           CALL "G2CAL05A" AS NESTED
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CAL05A.
       PROCEDURE DIVISION.
       MAIN.
           CALL "G2CAL05B" AS NESTED
           GOBACK.
       END PROGRAM G2CAL05A.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CAL05B.
       PROCEDURE DIVISION.
       MAIN.
           GOBACK.
       END PROGRAM G2CAL05B.
       END PROGRAM G2CAL05.
      *>--- test
      *> id: g2call15_by_value_alphanumeric_cd
      *> rules: [2002-SR-14.8.4.2-19]
      *> portable: unverified
      *>---
      *> §2002:14.8.4.2 SR19 -- "If identifier-4 or its corresponding
      *> formal parameter is specified with a BY VALUE phrase,
      *> identifier-4 shall be of class numeric, object, or pointer."
      *> The prohibition: the STATUS KEY of an input CD is "an
      *> elementary alphanumeric data item of 2 characters"
      *> (§2002:A.1.2.3 GR2), passed with the BY VALUE phrase written
      *> in a format 3 CALL. The formal parameter is numeric, as
      *> §2002:14.1.2 SR2 requires of a BY VALUE formal. Refused at
      *> 2002 at the CALL with the SR19 class diagnostic (the same
      *> argument also fails §2002:14.7.1.2.2's COMPUTE conformance,
      *> which every alphanumeric BY VALUE argument does).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CAL15N.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CDIN FOR INPUT
           SYMBOLIC QUEUE IS IN-QUEUE
           SYMBOLIC SOURCE IS IN-SOURCE
           TEXT LENGTH IS IN-LEN
           END KEY IS IN-END
           STATUS KEY IS IN-STATUS
           MESSAGE COUNT IS IN-COUNT.
       PROCEDURE DIVISION.
       M-P.
           MOVE "AB" TO IN-STATUS
           CALL "G2C15T" AS NESTED USING BY VALUE IN-STATUS
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2C15T.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-X PIC 9(2).
       PROCEDURE DIVISION USING BY VALUE L-X.
       T-P.
           GOBACK.
       END PROGRAM G2C15T.
       END PROGRAM G2CAL15N.
      *>--- test
      *> id: g2call15_by_value_numeric_cd
      *> rules: [2002-SR-14.8.4.2-19]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:14.8.4.2 SR19 -- "If identifier-4 or its corresponding
      *> formal parameter is specified with a BY VALUE phrase,
      *> identifier-4 shall be of class numeric, object, or pointer."
      *> The accepted side of the rule: two numeric items of an input
      *> CD record (§2002:A.1.2.3 GR2: TEXT LENGTH is an unsigned
      *> integer of 4 digits, MESSAGE COUNT one of 6 digits) passed by
      *> value in a format 3 CALL. IN-LEN carries the phrase itself;
      *> IN-COUNT has no phrase, and its formal parameter is BY VALUE,
      *> so §2002:14.8.4.3 GR9b: "BY VALUE is assumed". By value, the
      *> callee's MOVE to its formal leaves the caller's item alone.
      *> Fails if either CALL is refused, if a value arrives wrong, or
      *> if IN-LEN changes after the call. The facility is obsolete at
      *> 2002 and draws the warning COBOL0903, which does not fail it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CAL15.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CDIN FOR INPUT
           SYMBOLIC QUEUE IS IN-QUEUE
           SYMBOLIC SOURCE IS IN-SOURCE
           TEXT LENGTH IS IN-LEN
           END KEY IS IN-END
           STATUS KEY IS IN-STATUS
           MESSAGE COUNT IS IN-COUNT.
       PROCEDURE DIVISION.
       M-P.
           MOVE 42 TO IN-LEN
           MOVE 7 TO IN-COUNT
           CALL "G2C15S" AS NESTED USING BY VALUE IN-LEN IN-COUNT
           DISPLAY "AFTER " IN-LEN " " IN-COUNT
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2C15S.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-A PIC 9(4).
       01 L-B PIC 9(6).
       PROCEDURE DIVISION USING BY VALUE L-A L-B.
       S-P.
           DISPLAY "S " L-A " " L-B
           MOVE 99 TO L-A
           GOBACK.
       END PROGRAM G2C15S.
       END PROGRAM G2CAL15.
      *>--- test
      *> id: g2call06_literal1_categories
      *> rules: [2002-SR-14.8.4.2-2]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:14.8.4.2 SR2 (ALL FORMATS) - "Literal-1 shall be an
      *> alphanumeric or national literal." Both categories are written
      *> as literal-1 in Format 1 (on-overflow), Format 2 (on-exception)
      *> and, for the alphanumeric literal, Format 3 (AS NESTED). By
      *> §2002:14.8.4.3 GR3 "the value of literal-1 ... is the
      *> program-name of the program being called", so the national
      *> literal N"G2LTS" names the same program as "G2LTS".
      *> Each call reaches the contained program G2LTS, which prints
      *> "IN G2LTS"; the success path ignores ON OVERFLOW / ON EXCEPTION
      *> (GR3h) and runs NOT ON EXCEPTION. Derived lines:
      *>   IN G2LTS / 1 ALNUM F1
      *>   IN G2LTS / 2 NATIONAL F1
      *>   IN G2LTS / 3 ALNUM F2 OK
      *>   IN G2LTS / 4 NATIONAL F2 OK
      *>   IN G2LTS / 5 ALNUM F3
      *> Fails if: a national literal-1 is refused or names another
      *> program (an OVF / EXC line instead of IN G2LTS), or literal-1
      *> is refused in the on-overflow format. The prohibiting side
      *> (a numeric literal-1) is g2call07_literal1_numeric_refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2LTM.
       PROCEDURE DIVISION.
       MAIN.
           CALL "G2LTS" ON OVERFLOW DISPLAY "1 OVF" END-CALL
           DISPLAY "1 ALNUM F1"
           CALL N"G2LTS" ON OVERFLOW DISPLAY "2 OVF" END-CALL
           DISPLAY "2 NATIONAL F1"
           CALL "G2LTS"
               ON EXCEPTION DISPLAY "3 EXC"
               NOT ON EXCEPTION DISPLAY "3 ALNUM F2 OK"
           END-CALL
           CALL N"G2LTS"
               ON EXCEPTION DISPLAY "4 EXC"
               NOT ON EXCEPTION DISPLAY "4 NATIONAL F2 OK"
           END-CALL
           CALL "G2LTS" AS NESTED END-CALL
           DISPLAY "5 ALNUM F3"
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2LTS.
       PROCEDURE DIVISION.
       S1.
           DISPLAY "IN G2LTS"
           GOBACK.
       END PROGRAM G2LTS.
       END PROGRAM G2LTM.
      *>--- test
      *> id: g2call07_literal1_numeric_refused
      *> rules: [2002-SR-14.8.4.2-2]
      *> portable: unverified
      *>---
      *> §2002:14.8.4.2 SR2 (ALL FORMATS) - "Literal-1 shall be an
      *> alphanumeric or national literal." 123 is a numeric literal, so
      *> this Format 1 (on-overflow) CALL shall be refused at the CALL
      *> line. The accepted categories are g2call06_literal1_categories.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2LTN.
       PROCEDURE DIVISION.
       MAIN.
           CALL 123 ON OVERFLOW DISPLAY "OVF" END-CALL
           STOP RUN.
       END PROGRAM G2LTN.
      *>--- test
      *> id: g2call09_byref_object_data_refused
      *> rules: [2002-SR-14.8.4.2-3]
      *> portable: unverified
      *>---
      *> §2002:14.8.4.2 SR3 sentence 2 - "If the BY REFERENCE phrase is
      *> specified or implied, identifier-2 shall not be defined in the
      *> working-storage or file section of a factory or an instance
      *> object." OBJ-W is instance-object working storage, passed with
      *> BY REFERENCE implied (§2002:14.8.4.3 GR5), so the CALL shall be
      *> refused at its line. The permitted sections are
      *> g2call08_operand_sections.
       IDENTIFICATION DIVISION.
       CLASS-ID. G2OBR.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ-W PIC 9(4).
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. M1.
       PROCEDURE DIVISION.
       P1.
           CALL "G2OBRS" USING OBJ-W
           GOBACK.
       END METHOD M1.
       END OBJECT.
       END CLASS G2OBR.
      *>--- test
      *> id: g2call10_report_operand_refused
      *> rules: [2002-SR-14.8.4.2-3]
      *> portable: unverified
      *>---
      *> §2002:14.8.4.2 SR3 sentence 1 - "Identifier-2 shall reference an
      *> address-identifier or a data item defined in the file,
      *> working-storage, local-storage, linkage, or communication
      *> section." SC is the sum counter of a report section entry, which
      *> "behaves as a data item" (§2002:13.16.52.3 GR1) of the report
      *> section, a section SR3 does not admit, so the CALL shall be
      *> refused at its line. The admitted sections are
      *> g2call08_operand_sections.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2C10M.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPF ASSIGN TO "R1.RPT".
       DATA DIVISION.
       FILE SECTION.
       FD RPF REPORT IS RR.
       WORKING-STORAGE SECTION.
       01 W PIC 9(4) VALUE 1.
       REPORT SECTION.
       RD RR CONTROL FINAL PAGE LIMIT 20.
       01 TYPE DETAIL LINE 1.
          05 COLUMN 1 PIC 9(4) SOURCE W.
       01 TYPE CONTROL FOOTING FINAL LINE PLUS 1.
          05 SC COLUMN 1 PIC 9(4) SUM W.
       PROCEDURE DIVISION.
       MAIN.
           CALL "G2C10S" USING SC
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2C10S.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LR PIC 9(4).
       PROCEDURE DIVISION USING LR.
       S1.
           MOVE 5 TO LR
           GOBACK.
       END PROGRAM G2C10S.
       END PROGRAM G2C10M.
      *>--- test
      *> id: g2call11_byref_factory_data_refused
      *> rules: [2002-SR-14.8.4.2-3]
      *> portable: unverified
      *>---
      *> §2002:14.8.4.2 SR3 sentence 2 - "If the BY REFERENCE phrase is
      *> specified or implied, identifier-2 shall not be defined in the
      *> working-storage or file section of a factory or an instance
      *> object." FAC-W is factory working storage, passed with BY
      *> REFERENCE implied (§2002:14.8.4.3 GR5), so the CALL shall be
      *> refused at its line. The instance-object arm is
      *> g2call09_byref_object_data_refused.
       IDENTIFICATION DIVISION.
       CLASS-ID. G2OBF.
       IDENTIFICATION DIVISION.
       FACTORY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FAC-W PIC 9(4).
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. M1.
       PROCEDURE DIVISION.
       P1.
           CALL "G2OBRS" USING FAC-W
           GOBACK.
       END METHOD M1.
       END FACTORY.
       END CLASS G2OBF.
      *>--- test
      *> id: g2call08_operand_sections
      *> rules: [2002-SR-14.8.4.2-3, 2002-SR-14.8.4.2-7]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:14.8.4.2 SR3 - "Identifier-2 shall reference an
      *> address-identifier or a data item defined in the file,
      *> working-storage, local-storage, linkage, or communication
      *> section." §2002:14.8.4.2 SR7 - "Identifier-3 shall reference a
      *> data item defined in the file, working-storage, local-storage,
      *> linkage, or communication section." G2SDK holds an argument
      *> (identifier-2) and a RETURNING item (identifier-3) in each of
      *> the five sections, the communication section through the record
      *> of an input CD, and passes an address-identifier BY CONTENT.
      *> The calls use Format 1 (ON OVERFLOW), Format 2 (ON EXCEPTION)
      *> and Format 3 (AS NESTED), all under the ALL FORMATS rules.
      *> Contained G2SDX shows its argument, stores ZZZZ into it and
      *> returns the argument's entry value with "R" in position 1.
      *> By §2002:14.8.4.3 GR5 an argument with no phrase goes BY
      *> REFERENCE (Formats 1, 2), by GR9a1 an argument meeting SR3 goes
      *> BY REFERENCE (Format 3), and by GR4 the result is placed in
      *> identifier-3. Derived lines:
      *>   X FFFF / F ZZZZ RFFF       file section, Format 1
      *>   X WWWW / W ZZZZ RWWW       working-storage, Format 2
      *>   X LLLL / L ZZZZ RLLL       local-storage, Format 1
      *>   X KKKK / K ZZZZ RKKK       linkage, Format 2
      *>   X CCCC / C ZZZZ RCCC       communication (CD record), Format 1
      *>   X DDDD / D DDDD RDDD       CD item BY CONTENT: stays DDDD
      *>   X QQQQ / Q ZZZZ RQQQ       CD item, Format 3 AS NESTED
      *>   A ZZZZ                     ADDRESS OF WI BY CONTENT
      *>   M ZZZZ RKKK                the linkage legs reached the caller
      *> Fails if: an operand of any section (the communication section
      *> above all, which 2023 removed) is refused, a BY REFERENCE
      *> argument is passed by content (the section's line keeps its
      *> entry value), the BY CONTENT CD argument is changed, or a
      *> RETURNING item in any section misses the result. COBOL0903
      *> (the obsolete communication facility, §2002:G) is a warning.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2SDM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 MI PIC X(4) VALUE "KKKK".
       01 MR PIC X(4) VALUE SPACES.
       PROCEDURE DIVISION.
       MAIN.
           CALL "G2SDK" USING MI MR
           DISPLAY "M " MI " " MR
           GOBACK.
       END PROGRAM G2SDM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2SDK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "G2SDK.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 FREC.
          05 FR1 PIC X(4).
          05 FR2 PIC X(4).
       WORKING-STORAGE SECTION.
       01 WI PIC X(4) VALUE "WWWW".
       01 WR PIC X(4) VALUE SPACES.
       LOCAL-STORAGE SECTION.
       01 LI PIC X(4) VALUE "LLLL".
       01 LRR PIC X(4) VALUE SPACES.
       LINKAGE SECTION.
       01 KI PIC X(4).
       01 KR PIC X(4).
       COMMUNICATION SECTION.
       CD CI FOR INPUT
           SYMBOLIC QUEUE IS CQ.
       01 CREC.
          05 CI1 PIC X(4).
          05 CR3 PIC X(4).
          05 FILLER PIC X(79).
       PROCEDURE DIVISION USING KI KR.
       K1.
           OPEN OUTPUT F1
           MOVE "FFFF" TO FR1
           CALL "G2SDX" USING FR1 RETURNING FR2
               ON OVERFLOW DISPLAY "F OVF"
           END-CALL
           DISPLAY "F " FR1 " " FR2
           CLOSE F1
           CALL "G2SDX" USING WI RETURNING WR
               ON EXCEPTION DISPLAY "W EXC"
           END-CALL
           DISPLAY "W " WI " " WR
           CALL "G2SDX" USING LI RETURNING LRR
               ON OVERFLOW DISPLAY "L OVF"
           END-CALL
           DISPLAY "L " LI " " LRR
           CALL "G2SDX" USING KI RETURNING KR
               ON EXCEPTION DISPLAY "K EXC"
           END-CALL
           DISPLAY "K " KI " " KR
           MOVE "CCCC" TO CI1
           CALL "G2SDX" USING BY REFERENCE CI1 RETURNING CR3
               ON OVERFLOW DISPLAY "C OVF"
           END-CALL
           DISPLAY "C " CI1 " " CR3
           MOVE "DDDD" TO CI1
           CALL "G2SDX" USING BY CONTENT CI1 RETURNING CR3
           DISPLAY "D " CI1 " " CR3
           MOVE "QQQQ" TO CI1
           CALL "G2SDX" AS NESTED USING CI1 RETURNING CR3
           END-CALL
           DISPLAY "Q " CI1 " " CR3
           CALL "G2SDA" USING BY CONTENT ADDRESS OF WI
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2SDX.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LX PIC X(4).
       01 LXR PIC X(4).
       PROCEDURE DIVISION USING LX RETURNING LXR.
       X1.
           DISPLAY "X " LX
           MOVE LX TO LXR
           MOVE "R" TO LXR(1:1)
           MOVE "ZZZZ" TO LX
           GOBACK.
       END PROGRAM G2SDX.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2SDA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 LT PIC X(4) BASED.
       LINKAGE SECTION.
       01 LP USAGE POINTER.
       PROCEDURE DIVISION USING LP.
       A1.
           SET ADDRESS OF LT TO LP
           DISPLAY "A " LT
           GOBACK.
       END PROGRAM G2SDA.
       END PROGRAM G2SDK.
      *>--- test
      *> id: g2call12_returning_report_refused
      *> rules: [2002-SR-14.8.4.2-7]
      *> portable: unverified
      *>---
      *> §2002:14.8.4.2 SR7 - "Identifier-3 shall reference a data item
      *> defined in the file, working-storage, local-storage, linkage, or
      *> communication section." SC is the sum counter of a report
      *> section entry, which "behaves as a data item"
      *> (§2002:13.16.52.3 GR1) of the report section, a section SR7
      *> does not admit, so RETURNING SC shall be refused at the CALL
      *> line. The admitted sections are g2call08_operand_sections.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2C12M.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPF ASSIGN TO "R1.RPT".
       DATA DIVISION.
       FILE SECTION.
       FD RPF REPORT IS RR.
       WORKING-STORAGE SECTION.
       01 W PIC 9(4) VALUE 1.
       01 WX PIC X(4) VALUE "AAAA".
       REPORT SECTION.
       RD RR CONTROL FINAL PAGE LIMIT 20.
       01 TYPE DETAIL LINE 1.
          05 COLUMN 1 PIC 9(4) SOURCE W.
       01 TYPE CONTROL FOOTING FINAL LINE PLUS 1.
          05 SC COLUMN 1 PIC 9(4) SUM W.
       PROCEDURE DIVISION.
       MAIN.
           CALL "G2C12S" USING WX RETURNING SC
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2C12S.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LX PIC X(4).
       01 LR PIC 9(4).
       PROCEDURE DIVISION USING LX RETURNING LR.
       S1.
           MOVE 5 TO LR
           GOBACK.
       END PROGRAM G2C12S.
       END PROGRAM G2C12M.
