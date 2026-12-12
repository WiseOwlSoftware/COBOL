      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g2call05_three_formats
      *> rules: [2002-FMT-14.8.4.1]
      *> accept: [2002]
      *> portable: unverified
      *> main: yes
      *>---
      *> §2002:14.8.4.1 - the three 2002 CALL formats: Format 1
      *> (on-overflow, the form 2023 removed: "ON OVERFLOW is an archaic
      *> feature and its use should be avoided"), Format 2 (on-exception,
      *> the ON EXCEPTION / NOT ON EXCEPTION pair in brackets with choice
      *> indicators, so "The alternatives may be specified in any order",
      *> §2002:5.1.5.3) and Format 3 (program-prototype). Each leg writes
      *> a different spelling of the format; the values follow from
      *> §2002:14.8.4.3:
      *>  GR5  BY REFERENCE / BY CONTENT are transitive and BY REFERENCE
      *>       is assumed first (Formats 1, 2); GR4 places the result in
      *>       identifier-3; GR3 / GR3g a missing program raises
      *>       EC-PROGRAM-NOT-FOUND and "control is transferred to
      *>       imperative-statement-1"; GR3h after a successful call ON
      *>       OVERFLOW / ON EXCEPTION "is ignored" and NOT ON EXCEPTION
      *>       runs; GR11 OMITTED makes the omitted-argument condition
      *>       true in the callee.
      *> Derived lines:
      *>  1 F1 literal-1, BY REFERENCE B BY CONTENT N, RETURNING, ON
      *>    OVERFLOW, END-CALL: "S1 ABC 0001" then "1 XYZ 0001 0005"
      *>  2 F1 identifier-1, bare USING (implied BY REFERENCE), no
      *>    RETURNING, no END-CALL: "S2 ABC 0001" then "2 XYZ 0009"
      *>  3 F1 missing program: "3 OVERFLOW TAKEN"
      *>  4 F2 NOT ON EXCEPTION written before ON EXCEPTION, success:
      *>    "S1 ABC 0001" then "4 NOT-EXC 0005"
      *>  5 F2 missing program: "5 EXC TAKEN"
      *>  6 F3 program-prototype-name-1, BY VALUE arithmetic-expression
      *>    3*2+1, BY REFERENCE B, BY CONTENT boolean-expression
      *>    B"1010" B-AND B"0110" = B"0010": "P B=ABC", "P A=0007
      *>    C=0010", "6 R=0070"
      *>  7 F3 literal-1 AS prototype, BY VALUE literal, OMITTED, BY
      *>    CONTENT literal: "P B-OMITTED", "P A=0007 C=1111",
      *>    "7 R=0070"
      *>  8 F3 identifier-1 AS prototype: "P B=ABC", "P A=0002 C=1010",
      *>    "8 R=0020"
      *>  9 F3 literal-1 AS NESTED (contained program): "N ABC"
      *> 10 F3 program-prototype-name-1, BY VALUE identifier-4 (A = 3,
      *>    §2002:14.8.4.3 GR3a), BY REFERENCE B, BY CONTENT C:
      *>    "P B=ABC", "P A=0003 C=1010", "10 R=0030" (L-R = L-A * 10)
      *> 11 F3 BY CONTENT arithmetic-expression-1 A + 4 = 7 to a numeric
      *>    BY REFERENCE formal (§2002:14.8.4.2 SR16): "Q N=0007"
      *> Fails if: any spelling is refused at 2002 (Format 1 above all),
      *> an ON OVERFLOW / ON EXCEPTION branch runs after a successful
      *> call or is skipped after a failed one, the choice-indicator
      *> order is not accepted, or an argument mode is misapplied.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CFP IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-A PIC S9(4) BINARY.
       01 L-B PIC X(3).
       01 L-C PIC 1(4).
       01 L-R PIC 9(4).
       PROCEDURE DIVISION USING BY VALUE L-A
           BY REFERENCE OPTIONAL L-B L-C RETURNING L-R.
       END PROGRAM G2CFP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CFQ IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-N PIC S9(4) BINARY.
       PROCEDURE DIVISION USING L-N.
       END PROGRAM G2CFQ.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CFM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM G2CFP
           PROGRAM G2CFQ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A   PIC S9(4) BINARY VALUE 3.
       01 B   PIC X(3) VALUE "ABC".
       01 C   PIC 1(4) VALUE B"1010".
       01 N   PIC 9(4) VALUE 1.
       01 R   PIC 9(4) VALUE 0.
       01 NM1 PIC X(8) VALUE "G2CFS1".
       01 NM2 PIC X(8) VALUE "G2CFS2".
       01 NMP PIC X(8) VALUE "G2CFP".
       PROCEDURE DIVISION.
       MAIN.
           CALL "G2CFS1" USING BY REFERENCE B BY CONTENT N
               RETURNING R
               ON OVERFLOW DISPLAY "1 OVF"
           END-CALL
           DISPLAY "1 " B " " N " " R
           MOVE "ABC" TO B
           MOVE 1 TO N
           CALL NM2 USING B N ON OVERFLOW DISPLAY "2 OVF".
           DISPLAY "2 " B " " N
           CALL "G2NOSUCH" ON OVERFLOW DISPLAY "3 OVERFLOW TAKEN"
           END-CALL
           MOVE "ABC" TO B
           MOVE 1 TO N
           MOVE 0 TO R
           CALL NM1 USING B BY CONTENT N RETURNING R
               NOT ON EXCEPTION DISPLAY "4 NOT-EXC " R
               ON EXCEPTION DISPLAY "4 EXC"
           END-CALL
           CALL "G2NOSUCH" ON EXCEPTION DISPLAY "5 EXC TAKEN"
               NOT ON EXCEPTION DISPLAY "5 ?"
           END-CALL
           MOVE "ABC" TO B
           MOVE 0 TO R
           CALL G2CFP USING BY VALUE A * 2 + 1 BY REFERENCE B
               BY CONTENT C B-AND B"0110"
               RETURNING R
               ON EXCEPTION DISPLAY "6 EXC"
               NOT ON EXCEPTION DISPLAY "6 R=" R
           END-CALL
           MOVE 0 TO R
           CALL "G2CFP" AS G2CFP USING BY VALUE 7 OMITTED
               BY CONTENT B"1111" RETURNING R
           DISPLAY "7 R=" R
           MOVE 0 TO R
           CALL NMP AS G2CFP USING BY VALUE 2 BY REFERENCE B
               BY CONTENT C RETURNING R
           END-CALL
           DISPLAY "8 R=" R
           CALL "G2CFN" AS NESTED USING B END-CALL
           MOVE 0 TO R
           CALL G2CFP USING BY VALUE A BY REFERENCE B BY CONTENT C
               RETURNING R
           END-CALL
           DISPLAY "10 R=" R
           CALL G2CFQ USING BY CONTENT A + 4 END-CALL
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CFN.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-B PIC X(3).
       PROCEDURE DIVISION USING L-B.
       N1.
           DISPLAY "N " L-B
           GOBACK.
       END PROGRAM G2CFN.
       END PROGRAM G2CFM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CFS1.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-B PIC X(3).
       01 L-N PIC 9(4).
       01 L-R PIC 9(4).
       PROCEDURE DIVISION USING L-B L-N RETURNING L-R.
       S1.
           DISPLAY "S1 " L-B " " L-N
           MOVE "XYZ" TO L-B
           MOVE 9 TO L-N
           MOVE 5 TO L-R
           GOBACK.
       END PROGRAM G2CFS1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CFS2.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-B PIC X(3).
       01 L-N PIC 9(4).
       PROCEDURE DIVISION USING L-B L-N.
       S2.
           DISPLAY "S2 " L-B " " L-N
           MOVE "XYZ" TO L-B
           MOVE 9 TO L-N
           GOBACK.
       END PROGRAM G2CFS2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CFP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 DA PIC 9(4).
       01 DC PIC X(4).
       LINKAGE SECTION.
       01 L-A PIC S9(4) BINARY.
       01 L-B PIC X(3).
       01 L-C PIC 1(4).
       01 L-R PIC 9(4).
       PROCEDURE DIVISION USING BY VALUE L-A
           BY REFERENCE OPTIONAL L-B L-C RETURNING L-R.
       P1.
           IF L-B IS OMITTED
               DISPLAY "P B-OMITTED"
           ELSE
               DISPLAY "P B=" L-B
           END-IF
           MOVE L-A TO DA
           MOVE "????" TO DC
           IF L-C = B"0010" MOVE "0010" TO DC END-IF
           IF L-C = B"1010" MOVE "1010" TO DC END-IF
           IF L-C = B"1111" MOVE "1111" TO DC END-IF
           DISPLAY "P A=" DA " C=" DC
           COMPUTE L-R = L-A * 10
           GOBACK.
       END PROGRAM G2CFP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CFQ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 DN PIC 9(4).
       LINKAGE SECTION.
       01 L-N PIC S9(4) BINARY.
       PROCEDURE DIVISION USING L-N.
       Q1.
           MOVE L-N TO DN
           DISPLAY "Q N=" DN
           GOBACK.
       END PROGRAM G2CFQ.
      *>--- test
      *> id: g2call01_overflow_activating_instance
      *> rules: [2002-GR-14.8.4.3-1]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:14.8.4.3 GR1 -- "The instance of the program, function,
      *> or method that executes the CALL statement is the activating
      *> runtime element." The rule sits under ALL FORMATS; this case
      *> writes every CALL in Format 1 (on-overflow, §2002:14.8.4.1:
      *> "ON OVERFLOW is an archaic feature"), the 2002 format no
      *> later edition has.
      *> DERIVATION. §2002:11.9.3 GR4: RECURSIVE makes G2C1R
      *> recursive. §2002:8.6.3: "Each activated instance of the
      *> runtime element has its own copy of the item" of
      *> LOCAL-STORAGE, so each activation reads its own LS-TAG.
      *>   D=1 sets TAG 11                        R-ENTER D=1 TAG=11
      *>   D=1 calls itself; D=2 sets TAG 22      R-ENTER D=2 TAG=22
      *>   D=2 skips recursion, resumes           R-RESUME D=2 TAG=22
      *>   control returns to the D=1 INSTANCE    R-RESUME D=1 TAG=11
      *>   (GR1: the activator is that instance)
      *> No OVF line: every program is present, so no EC-PROGRAM
      *> condition and §2002:14.8.4.3 GR3h ignores ON OVERFLOW.
      *> Fails if: control resumes in the wrong instance (TAG=22 on the
      *> D=1 resume line), the D=2 activation shares the D=1 copy of
      *> LS-TAG, or ON OVERFLOW runs on a successful call.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2C1M.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-D PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN.
           CALL "G2C1R" USING WS-D ON OVERFLOW DISPLAY "OVF" END-CALL
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2C1R RECURSIVE.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 LS-TAG PIC 9(2) VALUE 0.
       01 LS-NEXT PIC 9.
       LINKAGE SECTION.
       01 LK-D PIC 9.
       PROCEDURE DIVISION USING LK-D.
       P.
           COMPUTE LS-TAG = LK-D * 11
           DISPLAY "R-ENTER D=" LK-D " TAG=" LS-TAG
           IF LK-D < 2
               COMPUTE LS-NEXT = LK-D + 1
               CALL "G2C1R" USING LS-NEXT
                   ON OVERFLOW DISPLAY "OVF"
               END-CALL
           END-IF
           DISPLAY "R-RESUME D=" LK-D " TAG=" LS-TAG
           GOBACK.
       END PROGRAM G2C1R.
       END PROGRAM G2C1M.
      *>--- test
      *> id: g2call04_default_entry_convention
      *> rules: [2002-GR-14.8.4.3-10]
      *> accept: [2002]
      *> portable: unverified
      *> main: yes
      *>---
      *> §2002:14.8.4.3 GR10 -- "Control is transferred to the called
      *> program in a manner consistent with the entry convention
      *> specified for the program." No program here has an
      *> ENTRY-CONVENTION clause; §2002:11.8.5.3 GR2: "The entry
      *> convention used when this clause is not specified is
      *> implementor-defined", except that naming follows 8.3.1.1.1.
      *> WiseOwl's one convention is COBOL (docs/conformance DOC-A.1-64;
      *> any entry-convention-name-1 is refused, COBOL2385, case
      *> pb232-entry-convention-name), its name mapping case-insensitive
      *> (DOC-A.1-68). §2002:8.3.1.1.1: a CALL that "specifies a
      *> program-prototype-name" takes "the naming convention and
      *> mapping used for the program-name" from "the entry convention
      *> of the called program"; §2002:14.8.4.3 GR3: otherwise
      *> "program-prototype-name-1 determines the externalized
      *> program-name of the program being called".
      *> The callee adds 1 to its BY REFERENCE formal and returns ten
      *> times the result.
      *>   CALL G2C4S USING WN RETURNING WR, WN=5  -> P1 WN=0006 WR=0060
      *>   CALL "g2c4s" AS G2C4S (lower case literal, the convention's
      *>   case-insensitive mapping reaches G2C4S) -> P2 WN=0007 WR=0070
      *> Fails if: control or the arguments do not cross the default
      *> convention (EC-PROGRAM-NOT-FOUND -> NF line, or wrong values).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2C4S IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-N PIC 9(4).
       01 LK-R PIC 9(4).
       PROCEDURE DIVISION USING LK-N RETURNING LK-R.
       END PROGRAM G2C4S.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2C4M.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM G2C4S.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WN PIC 9(4) VALUE 5.
       01 WR PIC 9(4) VALUE 0.
       PROCEDURE DIVISION.
       MAIN.
           CALL G2C4S USING WN RETURNING WR
               ON EXCEPTION DISPLAY "NF"
           END-CALL
           DISPLAY "P1 WN=" WN " WR=" WR
           CALL "g2c4s" AS G2C4S USING WN RETURNING WR
               ON EXCEPTION DISPLAY "NF"
           END-CALL
           DISPLAY "P2 WN=" WN " WR=" WR
           STOP RUN.
       END PROGRAM G2C4M.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2C4S.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-N PIC 9(4).
       01 LK-R PIC 9(4).
       PROCEDURE DIVISION USING LK-N RETURNING LK-R.
       S1.
           ADD 1 TO LK-N
           COMPUTE LK-R = LK-N * 10
           GOBACK.
       END PROGRAM G2C4S.
      *>--- test
      *> id: g2call14_positional_correspondence
      *> rules: [2002-GR-14.8.4.3-2]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:14.8.4.3 GR2 -- "This correspondence is positional and
      *> not by name equivalence." "The first argument corresponds to
      *> the first formal parameter, the second to the second". The rule
      *> is stated for ALL FORMATS, so each 2002 format is shown: format
      *> 1 (ON OVERFLOW, absent from later editions), format 2 (ON
      *> EXCEPTION) and format 3 (AS NESTED). Each callee names its
      *> formal parameters B then A, the reverse of the caller's
      *> arguments A then B, so a name match would show B=BBBB.
      *> Format 1: USING A B (BY REFERENCE assumed, §2002:14.8.4.3
      *>   GR5): the callee sees B=AAAA A=BBBB and its MOVE to its
      *>   first formal lands in the caller's A: A=1111 B=BBBB.
      *> Format 2: USING BY CONTENT B A: the callee sees B=BBBB A=1111;
      *>   BY CONTENT, so the caller's items are unchanged.
      *> Format 3: AS NESTED USING A B: the contained program sees
      *>   B=1111 A=BBBB and its MOVE to its first formal sets A=3333.
      *> Fails if any line shows a match by name or a lost argument.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CAL14.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(4) VALUE "AAAA".
       01 B PIC X(4) VALUE "BBBB".
       PROCEDURE DIVISION.
       M-P.
           CALL "G2C14S" USING A B
               ON OVERFLOW DISPLAY "F1 OVERFLOW (WRONG)"
           END-CALL
           DISPLAY "F1 AFTER A=" A " B=" B
           CALL "G2C14S" USING BY CONTENT B A
               ON EXCEPTION DISPLAY "F2 ON-EXC (WRONG)"
           END-CALL
           DISPLAY "F2 AFTER A=" A " B=" B
           CALL "G2C14N" AS NESTED USING A B
           DISPLAY "F3 AFTER A=" A " B=" B
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2C14N.
       DATA DIVISION.
       LINKAGE SECTION.
       01 B PIC X(4).
       01 A PIC X(4).
       PROCEDURE DIVISION USING B A.
       N-P.
           DISPLAY "N SEES B=" B " A=" A
           MOVE "3333" TO B
           GOBACK.
       END PROGRAM G2C14N.
       END PROGRAM G2CAL14.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2C14S.
       DATA DIVISION.
       LINKAGE SECTION.
       01 B PIC X(4).
       01 A PIC X(4).
       PROCEDURE DIVISION USING B A.
       S-P.
           DISPLAY "S SEES B=" B " A=" A
           MOVE "1111" TO B
           GOBACK.
       END PROGRAM G2C14S.
      *>--- test
      *> id: g2call03_overflow_transitivity_returning
      *> rules: [2002-GR-14.8.4.3-4, 2002-GR-14.8.4.3-5]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:14.8.4.3 GR5 (FORMATS 1 AND 2) -- "Both the BY CONTENT
      *> and BY REFERENCE phrases are transitive across the parameters
      *> that follow them until another BY CONTENT or BY REFERENCE
      *> phrase is encountered. If neither ... is specified prior to
      *> the first parameter, the BY REFERENCE phrase is assumed."
      *> §2002:14.8.4.3 GR4 -- "If a RETURNING phrase is specified, the
      *> result of the activated program is placed into identifier-3."
      *> §2002:14.8.4.2 SR7 lets identifier-3 be a communication-section
      *> item. §2002:14.1.3 GR8/GR9: a by-reference formal shares the
      *> argument's storage, a by-content one does not.
      *> The callee stores 1111/2222/3333/4444 into its four formals and
      *> returns 21 on its first activation, 42 on its second (static
      *> working-storage counter).
      *> F1 (Format 1, ON OVERFLOW): USING W1 BY CONTENT A B
      *>   BY REFERENCE D RETURNING R: W1 by reference (assumed), A and
      *>   B by content (transitive), D by reference, R gets 21:
      *>   F1 W1=1111 A=AAAA B=BBBB D=4444 R=0021
      *> F2 (Format 2, ON EXCEPTION): USING BY CONTENT W1 BY REFERENCE
      *>   QN A BY CONTENT D RETURNING MC, QN and MC CD record items:
      *>   NOEXC, then F2 W1=WWWW QN=2222 A=3333 D=DDDD MC=0042
      *> No OVF/EXC line: the callee exists (§2002:14.8.4.3 GR3h).
      *> Fails if: a phrase is not transitive (B or A changes, or keeps
      *> its value), the leading default is not BY REFERENCE (W1=WWWW on
      *> F1), RETURNING is not stored (R=0007, MC=0000), or a CD item is
      *> mishandled as an argument or as identifier-3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2C3M.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W1 PIC X(4).
       01 A  PIC X(4).
       01 B  PIC X(4).
       01 D  PIC X(4).
       01 R  PIC 9(4) VALUE 7.
       COMMUNICATION SECTION.
       CD CDIN FOR INPUT.
       01 CDREC.
          02 QN PIC X(4).
          02 MC PIC 9(4).
          02 FILLER PIC X(79).
       PROCEDURE DIVISION.
       MAIN.
           MOVE "WWWW" TO W1 MOVE "AAAA" TO A
           MOVE "BBBB" TO B  MOVE "DDDD" TO D
           CALL "G2C3S" USING W1 BY CONTENT A B BY REFERENCE D
               RETURNING R
               ON OVERFLOW DISPLAY "OVF"
           END-CALL
           DISPLAY "F1 W1=" W1 " A=" A " B=" B " D=" D " R=" R
           MOVE "WWWW" TO W1 MOVE "AAAA" TO A
           MOVE "QQQQ" TO QN MOVE "DDDD" TO D
           MOVE 0 TO MC
           CALL "G2C3S" USING BY CONTENT W1 BY REFERENCE QN A
               BY CONTENT D
               RETURNING MC
               ON EXCEPTION DISPLAY "EXC"
               NOT ON EXCEPTION DISPLAY "NOEXC"
           END-CALL
           DISPLAY "F2 W1=" W1 " QN=" QN " A=" A " D=" D " MC=" MC
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2C3S.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 0.
       LINKAGE SECTION.
       01 X1 PIC X(4).
       01 X2 PIC X(4).
       01 X3 PIC X(4).
       01 X4 PIC X(4).
       01 RR PIC 9(4).
       PROCEDURE DIVISION USING X1 X2 X3 X4 RETURNING RR.
       S1.
           ADD 1 TO N
           MOVE "1111" TO X1 MOVE "2222" TO X2
           MOVE "3333" TO X3 MOVE "4444" TO X4
           COMPUTE RR = N * 21
           GOBACK.
       END PROGRAM G2C3S.
       END PROGRAM G2C3M.
      *>--- test
      *> id: g2002-call-restricted-pointer-as-other-prototype
      *> rules: [2002-GR-14.8.4.3-7]
      *> accept: [2002]
      *> portable: unverified
      *> main: yes
      *>---
      *> kb/Work PB5714. §2002:14.8.4.3 GR7: "If the NESTED phrase is
      *> not specified, program-prototype-name-1, or the program
      *> prototype specified in the definition of identifier-1 if it is
      *> defined as a restricted program-pointer, is used to determine
      *> the characteristics of the called program". COBOL-2002 asks no
      *> agreement of the two prototypes: the rule that their
      *> signatures be the same is §2014:14.9.4.2 SR14, refused from
      *> 2014 (14.9.4-CALL/pb609-call-restricted-program-pointer-
      *> signature). PA is restricted to G2RPAA, whose formal L-N is
      *> required; the AS phrase names G2RPAB, whose formal is
      *> OPTIONAL, so the two signatures differ and the CALL compiles.
      *> WS-N PIC 9(4) is passed BY REFERENCE (assumed, §2002:14.8.4.3
      *> GR9a.1) to the program PA holds, G2RPAA, which adds 1: N=0008.
      *> The leg fails if the CALL is refused or WS-N is not shared.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2RPAA IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-N PIC 9(4).
       PROCEDURE DIVISION USING L-N.
       END PROGRAM G2RPAA.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2RPAB IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-N PIC 9(4).
       PROCEDURE DIVISION USING OPTIONAL L-N.
       END PROGRAM G2RPAB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2RPAM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM G2RPAA
           PROGRAM G2RPAB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TA IS TYPEDEF USAGE PROGRAM-POINTER TO G2RPAA.
       01 PA TYPE TA.
       01 WS-N PIC 9(4) VALUE 7.
       PROCEDURE DIVISION.
           SET PA TO ADDRESS OF PROGRAM G2RPAA
           CALL PA AS G2RPAB USING WS-N
           DISPLAY "N=" WS-N
           STOP RUN.
       END PROGRAM G2RPAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2RPAA.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-N PIC 9(4).
       PROCEDURE DIVISION USING L-N.
           ADD 1 TO L-N
           GOBACK.
       END PROGRAM G2RPAA.
      *>--- test
      *> id: g2call02_cd_single_identifier_argument
      *> rules: [2002-GR-14.8.4.3-8, 2002-GR-14.8.4.3-9]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:14.8.4.3 GR8 -- "An argument that consists merely of a
      *> single identifier or literal is regarded as an identifier or
      *> literal rather than an arithmetic or boolean expression."
      *> §2002:14.8.4.3 GR9a -- with no BY keyword and a BY REFERENCE
      *> formal, "if the argument meets the requirements of syntax rule
      *> 3, BY REFERENCE is assumed"; otherwise "BY CONTENT is assumed".
      *> §2002:14.8.4.2 SR3 admits "a data item defined in the file,
      *> working-storage, local-storage, linkage, or communication
      *> section", so a CD record item written alone is an identifier
      *> (GR8) that meets SR3 and goes BY REFERENCE (GR9a1): the
      *> callee's store is seen. The same item in parentheses is not
      *> "merely a single identifier"; it is an arithmetic expression,
      *> which does not meet SR3, so it goes BY CONTENT (GR9a2) and the
      *> callee's store is not seen. Working-storage WA is the control.
      *> Derived: QA=XYZ MC=0042 WA=XYZ, then MC-EXPR=0005.
      *> Fails if: a CD item is passed by content (QA=ABC or MC=0005 on
      *> line 1), or a parenthesized operand is passed by reference
      *> (MC-EXPR=0042). COBOL0903 (obsolete communication facility,
      *> §2002:G.2) is a warning and does not fail the case.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2C2M.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WA PIC X(3) VALUE "AAA".
       COMMUNICATION SECTION.
       CD CDIN FOR INPUT.
       01 CDREC.
          02 QA PIC X(3).
          02 MC PIC 9(4).
          02 FILLER PIC X(80).
       PROCEDURE DIVISION.
       MAIN.
           MOVE "ABC" TO QA
           MOVE 5 TO MC
           CALL "G2C2S" AS NESTED USING QA MC WA
           DISPLAY "QA=" QA " MC=" MC " WA=" WA
           MOVE 5 TO MC
           CALL "G2C2N" AS NESTED USING (MC)
           DISPLAY "MC-EXPR=" MC
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2C2S.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LA PIC X(3).
       01 LN PIC 9(4).
       01 LW PIC X(3).
       PROCEDURE DIVISION USING LA LN LW.
       S1.
           MOVE "XYZ" TO LA
           MOVE 42 TO LN
           MOVE "XYZ" TO LW
           GOBACK.
       END PROGRAM G2C2S.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2C2N.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LN PIC 9(4).
       PROCEDURE DIVISION USING LN.
       N1.
           MOVE 42 TO LN
           GOBACK.
       END PROGRAM G2C2N.
       END PROGRAM G2C2M.
      *>--- test
      *> id: g2002-call-on-overflow-numeric-target
      *> rules: [2002-SR-14.8.4.2-1]
      *> portable: unverified
      *>---
      *> §2002:14.8.4.2 SR1 - "Identifier-1 shall be defined as an
      *> alphanumeric, national, or program-pointer data item." A numeric
      *> identifier-1 in a Format 1 (on-overflow) CALL is none of the three,
      *> so the statement shall be refused at the CALL line. The accepted
      *> categories are g2002-call-on-overflow-operands.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CAL02.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A     PIC X(4) VALUE "AAAA".
       01 NUMID PIC 9(8) VALUE 1.
       PROCEDURE DIVISION.
       MAIN.
           CALL NUMID USING A ON OVERFLOW DISPLAY "OVERFLOW" END-CALL
           STOP RUN.
       END PROGRAM G2CAL02.
      *>--- test
      *> id: g2002-call-on-overflow-operands
      *> rules: [2002-SR-14.8.4.2-1, 2002-SR-14.8.4.2-4, 2002-SR-14.8.4.2-5, 2002-SR-14.8.4.2-9]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:14.8.4.2 SR1 - identifier-1 "shall be defined as an
      *> alphanumeric, national, or program-pointer data item"; SR4 - BY
      *> REFERENCE not specified or implied, or an address-identifier:
      *> "identifier-2 is a sending operand"; SR5 - BY REFERENCE specified or
      *> implied and not an address-identifier: "it is a receiving operand";
      *> SR9 - "Identifier-3 is a receiving operand". These sit under ALL
      *> FORMATS, so they govern 2002 Format 1 (on-overflow), the form 2023
      *> removed; every CALL here is Format 1 (§2002:14.8.4.1). SR3 and SR7
      *> admit the communication section, so leg 5 passes CD fields.
      *> EXPECTED VALUES, DERIVED FROM THE 2002 RULES:
      *>  1. alphanumeric identifier-1 (SR1): its content is the
      *>     program-name (§2002:14.8.4.3 GR3). A BY REFERENCE is receiving
      *>     (SR5): the callee's XXXX reaches it. B BY CONTENT is sending
      *>     (SR4): BBBB stays. RV is receiving (SR9) and gets the result
      *>     (GR4): 0042. The call succeeds, so ON OVERFLOW is ignored
      *>     (GR3h): no "1 OVERFLOW" line.
      *>  2. national identifier-1 (SR1); A has no phrase before it, so
      *>     BY REFERENCE is assumed (GR5): XXXX BBBB 0042.
      *>  3. program-pointer identifier-1 (SR1), set by Format 8 SET from
      *>     a program-address-identifier (§2002:14.8.35.2 SR20;
      *>     §2002:8.4.2.12.3 GR1): it contains the location of the
      *>     program (GR3). A and B are both implied BY REFERENCE
      *>     (GR5), both receiving (SR5): XXXX XXXX 0042.
      *>  4. a name no program has: EC-PROGRAM-NOT-FOUND (GR3) and ON
      *>     OVERFLOW gets control (GR3g): "4 OVERFLOW".
      *>  5. CD fields: OTL BY CONTENT is sending (SR4) and stays 0005; OST
      *>     BY REFERENCE is receiving (SR5) and becomes NO; ODC as the
      *>     RETURNING item is receiving (SR9) and gets 0077.
      *>  6-7. smoke check, not an SR4 witness: ADDRESS OF A is an
      *>     address-identifier, and each evaluation creates a new unique
      *>     data item (§2002:8.4.2.11.3 GR1), so the callee nulling its
      *>     formal cannot be observed in the caller under either mode.
      *>     The callee reads AAAA through it and stores QQQQ through it;
      *>     the second call still reaches A (LX=QQQQ) and A is QQQQ.
      *> Each leg fails if a BY CONTENT store leaks back, a BY REFERENCE
      *> store is lost, the RETURNING item is not stored, a permitted
      *> identifier-1 category is refused or misresolved, or ON OVERFLOW
      *> fires on a successful call or not on a missing program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CAL01.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PN  PIC X(8) VALUE "G2CAL01S".
       01 PNN PIC N(8) VALUE N"G2CAL01S".
       01 PP  USAGE PROGRAM-POINTER.
       01 PX  PIC X(8) VALUE "G2CAL0NO".
       01 A   PIC X(4) VALUE "AAAA".
       01 B   PIC X(4) VALUE "BBBB".
       01 RV  PIC 9(4) VALUE 0.
       COMMUNICATION SECTION.
       CD CDOUT FOR OUTPUT
           DESTINATION COUNT IS ODC
           TEXT LENGTH IS OTL
           STATUS KEY IS OST.
       PROCEDURE DIVISION.
       MAIN.
           CALL PN USING BY REFERENCE A BY CONTENT B
               RETURNING RV
               ON OVERFLOW DISPLAY "1 OVERFLOW"
           END-CALL
           DISPLAY "1 " A " " B " " RV
           MOVE "AAAA" TO A MOVE "BBBB" TO B MOVE 0 TO RV
           CALL PNN USING A BY CONTENT B RETURNING RV
               ON OVERFLOW DISPLAY "2 OVERFLOW"
           END-CALL
           DISPLAY "2 " A " " B " " RV
           MOVE "AAAA" TO A MOVE "BBBB" TO B MOVE 0 TO RV
           SET PP TO ADDRESS OF PROGRAM "G2CAL01S"
           CALL PP USING A B RETURNING RV
               ON OVERFLOW DISPLAY "3 OVERFLOW"
           END-CALL
           DISPLAY "3 " A " " B " " RV
           CALL PX USING A ON OVERFLOW DISPLAY "4 OVERFLOW" END-CALL
           MOVE 5 TO OTL MOVE "OK" TO OST MOVE 0 TO ODC
           CALL "G2CAL01T" USING BY CONTENT OTL BY REFERENCE OST
               RETURNING ODC
               ON OVERFLOW DISPLAY "5 OVERFLOW"
           END-CALL
           DISPLAY "5 " OTL " " OST " " ODC
           MOVE "AAAA" TO A
           CALL "G2CAL01U" USING BY CONTENT ADDRESS OF A
               ON OVERFLOW DISPLAY "6 OVERFLOW"
           END-CALL
           CALL "G2CAL01U" USING BY CONTENT ADDRESS OF A
               ON OVERFLOW DISPLAY "7 OVERFLOW"
           END-CALL
           DISPLAY "7 " A
           GOBACK.
       END PROGRAM G2CAL01.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CAL01S.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LA PIC X(4).
       01 LB PIC X(4).
       01 LR PIC 9(4).
       PROCEDURE DIVISION USING LA LB RETURNING LR.
       MAIN.
           MOVE "XXXX" TO LA LB
           MOVE 42 TO LR
           GOBACK.
       END PROGRAM G2CAL01S.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CAL01T.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L1 PIC 9(4).
       01 L2 PIC XX.
       01 LR PIC 9(4).
       PROCEDURE DIVISION USING L1 L2 RETURNING LR.
       MAIN.
           MOVE 9 TO L1
           MOVE "NO" TO L2
           MOVE 77 TO LR
           GOBACK.
       END PROGRAM G2CAL01T.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CAL01U.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LP USAGE POINTER.
       01 LX PIC X(4) BASED.
       PROCEDURE DIVISION USING LP.
       MAIN.
           IF LP = NULL
               DISPLAY "LP=NULL"
           ELSE
               SET ADDRESS OF LX TO LP
               DISPLAY "LX=" LX
               MOVE "QQQQ" TO LX
           END-IF
           SET LP TO NULL
           GOBACK.
       END PROGRAM G2CAL01U.
      *>--- test
      *> id: g2002-call-as-nested-any-length-returning-refused
      *> rules: [2002-SR-14.8.4.2-10]
      *> portable: unverified
      *>---
      *> kb/Work PB5611. §2002:14.8.4.2 SR10, under ALL FORMATS:
      *> "Identifier-2, identifier-3, and identifier-4 shall not be
      *> described with the ANY LENGTH clause". Identifier-3 is the
      *> RETURNING item: G2ALRA's formal AL is ANY LENGTH, and its
      *> CALL ... AS NESTED (format 3) RETURNING AL is refused at 2002.
      *> From 2014 format 3 bans only identifier-4 (§2014:14.9.4.2 SR18)
      *> and the same CALL is legal
      *> (13.18.2-ANY-LENGTH/pb1167_any_length_returning, from 2014).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2ALRM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(5) VALUE "ABCDE".
       PROCEDURE DIVISION.
           CALL "G2ALRA" AS NESTED USING W
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2ALRA.
       DATA DIVISION.
       LINKAGE SECTION.
       01 AL PIC X ANY LENGTH.
       PROCEDURE DIVISION USING AL.
           CALL "G2ALRB" AS NESTED RETURNING AL
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2ALRB.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC X ANY LENGTH.
       PROCEDURE DIVISION RETURNING R.
           MOVE "ZYXWV" TO R
           EXIT PROGRAM.
       END PROGRAM G2ALRB.
       END PROGRAM G2ALRA.
       END PROGRAM G2ALRM.
      *>--- test
      *> id: g2002-call-as-nested-any-length-using-refused
      *> rules: [2002-SR-14.8.4.2-10]
      *> portable: unverified
      *>---
      *> kb/Work PB5611. §2002:14.8.4.2 SR10, under ALL FORMATS:
      *> "Identifier-2, identifier-3, and identifier-4 shall not be
      *> described with the ANY LENGTH clause". G2ALUA's formal LA is
      *> ANY LENGTH (a contained program may describe one), and its
      *> CALL ... AS NESTED (format 3) passes LA on as identifier-2
      *> (BY REFERENCE, assumed from the formal by §2002:14.8.4.3 GR9a.1),
      *> so the CALL is refused at 2002. From 2014 the rule is split by
      *> format (§2014:14.9.4.2 SR11, SR18) and the same CALL is legal
      *> (14.9.4-CALL/pb240_call_operand_screens, accepted from 2014).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2ALUM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(6) VALUE "ABCDEF".
       PROCEDURE DIVISION.
           CALL "G2ALUA" AS NESTED USING W
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2ALUA.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LA PIC X ANY LENGTH.
       PROCEDURE DIVISION USING LA.
           CALL "G2ALUB" AS NESTED USING LA
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2ALUB.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LB PIC X ANY LENGTH.
       PROCEDURE DIVISION USING LB.
           EXIT PROGRAM.
       END PROGRAM G2ALUB.
       END PROGRAM G2ALUA.
       END PROGRAM G2ALUM.
      *>--- test
      *> id: g2call12_as_nested
      *> rules: [2002-SR-14.8.4.2-12]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:14.8.4.2 SR12 - "The NESTED phrase may be specified only
      *>   in a program definition." The granted form: CALL literal-1 AS
      *>   NESTED (format 3) written in a program definition, naming a
      *>   program directly contained in the calling program
      *>   (§2002:14.8.4.2 SR13). The case shows the form accepted and
      *>   that control reaches the contained program and returns.
      *> EXPECTED OUTPUT, DERIVED:
      *>   G2CALLIN-ENTERED   the CALL transfers control to the nested
      *>                      program, which displays this line.
      *>   ARG=AFTER          the BY REFERENCE argument (implied) is the
      *>                      nested program's formal; its MOVE is seen
      *>                      by the caller after control returns.
      *>   G2CALL12-DONE      control returns to the caller after the
      *>                      CALL and the program continues.
      *> Each leg can fail: a refusal of AS NESTED in a program
      *> definition rejects the program; a CALL bound to no program, or
      *> to the wrong one, loses line 1; a wrong argument mode loses
      *> line 2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CALL12.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-ARG PIC X(5) VALUE "PRIOR".
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL "G2CALLIN" AS NESTED USING WS-ARG
           DISPLAY "ARG=" WS-ARG
           DISPLAY "G2CALL12-DONE"
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CALLIN.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-ARG PIC X(5).
       PROCEDURE DIVISION USING L-ARG.
       IN-PARA.
           DISPLAY "G2CALLIN-ENTERED"
           MOVE "AFTER" TO L-ARG
           GOBACK.
       END PROGRAM G2CALLIN.
       END PROGRAM G2CALL12.
