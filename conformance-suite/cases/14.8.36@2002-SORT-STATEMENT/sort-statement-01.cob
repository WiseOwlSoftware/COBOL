      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g2-sort-use-not-normal
      *> rules: [2002-GR-14.8.36.3-16]
      *> accept: [2002]
      *> portable: unverified
      *>---
       >>TURN EC-SORT-MERGE-ACTIVE CHECKING ON
      *> §2002:14.8.36.3 GR16 - "If a USE procedure invoked while a
      *> format 1 SORT statement is active does not complete normally,
      *> the SORT statement is terminated."
      *>  . §2002:14.8.36.3 GR9: the input procedure's range includes
      *>    declarative statements executed as a result of its
      *>    statements, so D-NF, run by the OPEN of the absent file NF
      *>    (I-O status 35, §2002:9.1.12.5), runs while the SORT is
      *>    active.
      *>  . §2002:14.5.12.1.1 GR1: a RESUME executed in the declarative
      *>    means it does not complete normally; GR16 terminates the
      *>    SORT. RESUME AT L1-LANDED is a GO TO (§2002:14.8.31.3 GR3).
      *>  . GR9: a format 1 SORT executed in the range of an active
      *>    SORT's input procedure sets EC-SORT-MERGE-ACTIVE (fatal,
      *>    checked ON above, no USE for it: the run unit ends
      *>    abnormally, §2002:14.5.12.1.2). L1-LANDED is reached by a
      *>    transfer of control from that range, so the L2 SORT runs,
      *>    and its L2-OUT lines print, only because GR16 terminated
      *>    the L1 SORT.
      *> EXPECTED, derived from those rules:
      *>  L1-USE=35, L1-LANDED (no L1-IN-AFTER-OPEN, no L1-OUT line:
      *>  the terminated SORT's output procedure never runs), then
      *>  L2-OUT=Y, L2-OUT=Z (the reused sort file, ascending, GR7 a)),
      *>  L2-AFTER, DONE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2SRT16.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT NF ASSIGN TO "g2srt16-absent.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS FS.
           SELECT SW ASSIGN TO "g2srt16w.tmp".
       DATA DIVISION.
       FILE SECTION.
       FD NF.
       01 NF-REC PIC X.
       SD SW.
       01 SR PIC X.
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       01 LEG PIC XX.
       01 EOFF PIC X.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-NF SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON NF.
       D-NF-P.
           DISPLAY LEG "-USE=" FS.
           RESUME AT L1-LANDED.
       END DECLARATIVES.
       MAIN SECTION.
       L1.
           MOVE "L1" TO LEG.
           SORT SW ASCENDING KEY SR
               INPUT PROCEDURE IS IN-OPEN
               OUTPUT PROCEDURE IS OUT-ALL.
           DISPLAY "L1-NOT-REACHED".
       L1-LANDED.
           DISPLAY "L1-LANDED".
       L2.
           MOVE "L2" TO LEG.
           SORT SW ASCENDING KEY SR
               INPUT PROCEDURE IS IN-ZY
               OUTPUT PROCEDURE IS OUT-ALL.
           DISPLAY "L2-AFTER".
           DISPLAY "DONE".
           GOBACK.
       IN-OPEN-S SECTION.
       IN-OPEN.
           MOVE "B" TO SR.
           RELEASE SR.
           OPEN INPUT NF.
           DISPLAY LEG "-IN-AFTER-OPEN".
           MOVE "A" TO SR.
           RELEASE SR.
       IN-ZY-S SECTION.
       IN-ZY.
           MOVE "Z" TO SR.
           RELEASE SR.
           MOVE "Y" TO SR.
           RELEASE SR.
       OUT-ALL-S SECTION.
       OUT-ALL.
           MOVE "N" TO EOFF.
           PERFORM UNTIL EOFF = "Y"
               RETURN SW AT END MOVE "Y" TO EOFF
                   NOT AT END DISPLAY LEG "-OUT=" SR
               END-RETURN
           END-PERFORM.
       END PROGRAM G2SRT16.
      *>--- test
      *> id: pb5760-release-resume-ends-sort
      *> rules: [2002-GR-14.8.36.3-16, 2002-GR-13.16.41.3-14]
      *> accept: [2002]
      *> portable: unverified
      *>---
       >>TURN EC-SORT-MERGE CHECKING ON
      *> §2002:14.8.36.3 GR16 - "If a USE procedure invoked while a
      *> format 1 SORT statement is active does not complete normally,
      *> the SORT statement is terminated."
      *>  . The first RELEASE gives a 9-character record to an SD of 2
      *>    to 5 characters: EC-SORT-MERGE-RELEASE (§2002:13.16.41.3
      *>    GR14), and D-R runs while the SORT is active.
      *>  . §2002:14.5.12.1.1: a RESUME executed in the declarative
      *>    means it does not complete normally, so GR16 terminates the
      *>    SORT. Neither the rest of FEED nor DRAIN runs; control
      *>    goes on after the SORT statement.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5760A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT S3 ASSIGN TO "pb5760a-s3.srt".
       DATA DIVISION.
       FILE SECTION.
       SD S3 RECORD IS VARYING IN SIZE FROM 2 TO 5 CHARACTERS
             DEPENDING ON VLEN.
       01 R3.
          05 R3-H PIC X(2).
          05 FILLER PIC X(3).
       WORKING-STORAGE SECTION.
       01 VLEN PIC 99.
       01 EOF PIC 9.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-R SECTION.
           USE AFTER EXCEPTION CONDITION EC-SORT-MERGE-RELEASE.
       D-R-P.
           DISPLAY "DECL " FUNCTION EXCEPTION-STATUS(1:21).
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           SORT S3 ON ASCENDING KEY R3-H
               INPUT PROCEDURE IS FEED OUTPUT PROCEDURE IS DRAIN.
           DISPLAY "END".
           GOBACK.
       FEED.
           MOVE "BBBBB" TO R3. MOVE 9 TO VLEN.
           RELEASE R3.
           DISPLAY "AFTER BAD RELEASE".
           MOVE "AAAAA" TO R3. MOVE 3 TO VLEN.
           RELEASE R3.
           DISPLAY "AFTER GOOD RELEASE".
       DRAIN.
           MOVE 0 TO EOF.
           PERFORM UNTIL EOF = 1
             RETURN S3 AT END MOVE 1 TO EOF
               NOT AT END DISPLAY "RET [" R3 "] L=" VLEN
             END-RETURN
           END-PERFORM.
       END PROGRAM PB5760A.
      *>--- test
      *> id: g2-sort-key-significance
      *> rules: [2002-GR-14.8.36.3-2]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:14.8.36.3 GR2 - "The order of significance of the keys
      *> is the order in which they are specified in the SORT
      *> statement, without regard to their association with
      *> ASCENDING or DESCENDING phrases." Both branches: the order in
      *> which the table elements are stored (format 2) and the order
      *> in which records are returned (format 1).
      *> The data "A1B2A2B1" has ties on each key, so every leg's
      *> result depends on which key is most significant. No two
      *> elements are equal on both keys (GR4 never applies).
      *> EXPECTED, derived from GR2 with GR1 (direction transitive),
      *> GR18 a)/b)/c) (tables) and GR7 a)/b)/c) (files):
      *>  T1 DESCENDING J2 ASCENDING J1: J2 first, desc: (B2 A2)
      *>     then (A1 B1), ties by J1 asc   => A2B2A1B1
      *>     (a compiler grouping ASCENDING keys first gives A2A1B2B1)
      *>  T2 ASCENDING J1 DESCENDING J2: J1 first => A2A1B2B1
      *>  T3 ASCENDING KEY J2 J1 (both asc, J2 first) => A1B1A2B2
      *>  T4 ASCENDING KEY J1 J2 => A1A2B1B2
      *>  F1 file SORT DESCENDING K2 ASCENDING K1 => A2 B2 A1 B1
      *>  F2 file SORT ASCENDING K1 DESCENDING K2 => A2 A1 B2 B1
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2SRT02.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "g2srt02w.tmp".
       DATA DIVISION.
       FILE SECTION.
       SD SW.
       01 SR.
          05 K1 PIC X.
          05 K2 PIC 9.
       WORKING-STORAGE SECTION.
       01 G3.
          02 E3 OCCURS 4.
             03 J1 PIC X.
             03 J2 PIC 9.
       01 INIT-V PIC X(8) VALUE "A1B2A2B1".
       01 LEG PIC XX.
       01 I PIC 9.
       01 EOFF PIC X.
       PROCEDURE DIVISION.
       MAIN SECTION.
       M1.
           MOVE INIT-V TO G3.
           SORT E3 DESCENDING KEY J2 ASCENDING KEY J1.
           DISPLAY "T1 " G3.
           MOVE INIT-V TO G3.
           SORT E3 ASCENDING KEY J1 DESCENDING KEY J2.
           DISPLAY "T2 " G3.
           MOVE INIT-V TO G3.
           SORT E3 ASCENDING KEY J2 J1.
           DISPLAY "T3 " G3.
           MOVE INIT-V TO G3.
           SORT E3 ASCENDING KEY J1 J2.
           DISPLAY "T4 " G3.
           MOVE "F1" TO LEG.
           SORT SW DESCENDING KEY K2 ASCENDING KEY K1
               INPUT PROCEDURE IS IN-P
               OUTPUT PROCEDURE IS OUT-P.
           MOVE "F2" TO LEG.
           SORT SW ASCENDING KEY K1 DESCENDING KEY K2
               INPUT PROCEDURE IS IN-P
               OUTPUT PROCEDURE IS OUT-P.
           GOBACK.
       IN-P SECTION.
       IN-1.
           MOVE INIT-V TO G3.
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 4
               MOVE E3 (I) TO SR
               RELEASE SR
           END-PERFORM.
       OUT-P SECTION.
       OUT-1.
           MOVE "N" TO EOFF.
           PERFORM UNTIL EOFF = "Y"
               RETURN SW AT END MOVE "Y" TO EOFF
                   NOT AT END DISPLAY LEG " " SR
               END-RETURN
           END-PERFORM.
       END PROGRAM G2SRT02.
      *>--- test
      *> id: pb5612_nested_sort_in_input_procedure_fatal_2002
      *> rules: [2002-GR-14.8.36.3-9]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> kb/Work PB5612 (VCR row 7.133). §2002:14.8.36.3 GR9 (cite.py --check): "If the range of the input procedure
      *> causes the execution of any MERGE, RETURN, or format 1 SORT statements, the EC-SORT-MERGE-ACTIVE exception
      *> condition is set to exist". EC-SORT-MERGE-ACTIVE is Fatal (Table 14), checking is on and no USE procedure
      *> applies: §2002:14.5.12.1.2 GR4 (cite.py --check): "If checking for the exception condition is enabled,
      *> execution of the run unit is terminated abnormally". GR9 leaves the SORT's results undefined, not the fatal
      *> procedure. Expected: "BEFORE-INNER", then the run unit ends at the inner SORT (stderr and exit status are not
      *> compared): "AFTER-INNER", "O=B" and "AFTER-OUTER" are never displayed.
       >>TURN EC-SORT-MERGE-ACTIVE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5612NS2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "pb5612ns2-w.srt".
           SELECT SW2 ASSIGN TO "pb5612ns2-v.srt".
       DATA DIVISION.
       FILE SECTION.
       SD SW.
       01 SR PIC X.
       SD SW2.
       01 SR2 PIC X.
       WORKING-STORAGE SECTION.
       01 EOFF PIC X.
       PROCEDURE DIVISION.
       MAIN SECTION.
       M1.
           SORT SW ASCENDING KEY SR
               INPUT PROCEDURE IS IN-P
               OUTPUT PROCEDURE IS OUT-P.
           DISPLAY "AFTER-OUTER".
           GOBACK.
       IN-P SECTION.
       IN-1.
           MOVE "B" TO SR.
           RELEASE SR.
           DISPLAY "BEFORE-INNER".
           SORT SW2 ASCENDING KEY SR2
               INPUT PROCEDURE IS IN2
               OUTPUT PROCEDURE IS OUT2.
           DISPLAY "AFTER-INNER".
       OUT-P SECTION.
       OUT-1.
           RETURN SW AT END DISPLAY "EOF" NOT AT END DISPLAY "O=" SR
           END-RETURN.
       IN2 SECTION.
       IN2-1.
           MOVE "Q" TO SR2.
           RELEASE SR2.
       OUT2 SECTION.
       OUT2-1.
           RETURN SW2 AT END DISPLAY "EOF2" NOT AT END DISPLAY "O2=" SR2
           END-RETURN.
       END PROGRAM PB5612NS2.
      *>--- test
      *> id: g2-sort-placement-permitted
      *> rules: [2002-SR-14.8.36.2-1]
      *> accept: [2002]
      *> portable: unverified
      *>---
       >>TURN EC-USER-G2S1 EC-SORT-MERGE-ACTIVE CHECKING ON
      *> §2002:14.8.36.2 SR1 - "A SORT statement may appear anywhere
      *> in the procedure division except that a format 1 SORT
      *> statement shall not appear in the declarative portion."
      *> The granted placements are exercised here:
      *>  . a format 2 (table) SORT written in a declarative procedure
      *>    (D1-P) - only format 1 is barred from the declaratives;
      *>  . a format 1 (file) SORT written inside another SORT's input
      *>    procedure (IN-P) and output procedure (OUT-P). SR1 bars
      *>    only the declaratives; 2002 bars EXECUTING a file SORT in
      *>    the range of an input/output procedure (§2002:14.8.36.3
      *>    GR9, GR12: EC-SORT-MERGE-ACTIVE at run time), so those
      *>    SORTs are guarded by a condition that is never true.
      *> (The refusal of a file SORT in the declaratives is
      *> conformance-suite/cases/14.9.40-SORT/
      *> pb1139-sort-in-declarative,
      *> refused at 2002.)
      *> EXPECTED, derived from the 2002 rules:
      *>  DECL ABC  - RAISE sets the non-fatal EC-USER-G2S1 (checking
      *>    on), D1 runs (§2002:14.5.12.1.3); its SORT E ASCENDING has
      *>    no data-name-1, so each element is its own key
      *>    (§2002:14.8.36.3 GR22) and "CAB" is stored ascending
      *>    (GR18 a)) as "ABC".
      *>  AFTER ABC - D1 completes normally, execution continues after
      *>    the RAISE (§2002:14.5.12.1.3).
      *>  OUT=A, OUT=B - the file SORT returns B,A ascending (GR7 a));
      *>    the guarded SORTs never execute.
      *>  DONE.
      *> Each leg fails if the compiler refuses the table SORT in a
      *> declarative or a file SORT written in a SORT procedure (a
      *> 2023-style placement refusal), or if the sorts misorder.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2SRT03.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "g2srt01w.tmp".
           SELECT SW2 ASSIGN TO "g2srt01v.tmp".
           SELECT F1 ASSIGN TO "g2srt01a.dat".
           SELECT F3 ASSIGN TO "g2srt01b.dat".
       DATA DIVISION.
       FILE SECTION.
       SD SW.
       01 SR PIC X.
       SD SW2.
       01 SR2 PIC X.
       FD F1.
       01 R1 PIC X.
       FD F3.
       01 R3 PIC X.
       WORKING-STORAGE SECTION.
       01 T VALUE "CAB".
          05 E PIC X OCCURS 3.
       01 NEVER PIC X VALUE "N".
       01 EOFF PIC X.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-USER-G2S1.
       D1-P.
           SORT E ASCENDING.
           DISPLAY "DECL " T.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           RAISE EXCEPTION EC-USER-G2S1.
           DISPLAY "AFTER " T.
           SORT SW ASCENDING KEY SR
               INPUT PROCEDURE IS IN-P
               OUTPUT PROCEDURE IS OUT-P.
           DISPLAY "DONE".
           GOBACK.
       IN-P SECTION.
       IN-1.
           MOVE "B" TO SR.
           RELEASE SR.
           MOVE "A" TO SR.
           RELEASE SR.
           IF NEVER = "Y"
               SORT SW2 ASCENDING KEY SR2 USING F1 GIVING F3
           END-IF.
       OUT-P SECTION.
       OUT-1.
           MOVE "N" TO EOFF.
           PERFORM UNTIL EOFF = "Y"
               RETURN SW AT END MOVE "Y" TO EOFF
                   NOT AT END DISPLAY "OUT=" SR
               END-RETURN
           END-PERFORM.
           IF NEVER = "Y"
               SORT SW2 DESCENDING KEY SR2 USING F1 GIVING F3
           END-IF.
       END PROGRAM G2SRT03.
      *>--- test
      *> id: pb5641_table_sort_nested_subject_all
      *> rules: [2002-SR-14.8.36.2-13]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:14.8.36.2 SR13: "If data-name-2 is subject to more than one level of OCCURS clauses, subscripts shall be
      *> specified for all levels with the exception that the rightmost subscript shall be the word ALL." E lies in
      *> ROW OCCURS 2, so SORT E (2, ALL) sorts row 2: CBA FED becomes CBA DEF, then SORT E (1, ALL) gives ABC DEF.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5641-ALL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T VALUE "CBAFED".
          05 ROW OCCURS 2.
             10 E PIC X OCCURS 3.
       PROCEDURE DIVISION.
       MAIN.
           SORT E (2, ALL) ASCENDING.
           DISPLAY T.
           SORT E (1, ALL) ASCENDING.
           DISPLAY T.
           GOBACK.
       END PROGRAM PB5641-ALL.
      *>--- test
      *> id: pb5658_sort_table_key_subscripted
      *> rules: [2002-SR-14.8.36.2-14]
      *> portable: unverified
      *>---
      *> kb/Work PB5658 - the table SORT's key data-name names the key
      *> data item of every table element: "the table element containing
      *> the key data item with the lower value has the lower occurrence
      *> number".
      *>   cite.py: OK  §2002:14.8.36.3 GR18
      *> A subscript names one element's key data item, so WiseOwl COBOL
      *> refuses it at COBOL-2002 (docs/conformance, D-CLAUSE-
      *> SUBSCRIPT); COBOL-2014 and COBOL-2023 say so outright: "Key
      *> data items shall not be subscripted", "Key data names shall not
      *> be subscripted".
      *>   cite.py: OK  §2014:14.9.36.2 SR14b
      *>   cite.py: OK  §2023:14.9.40.3 SR14b
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P5658T1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TT.
          05 TE OCCURS 3.
             10 TK PIC 9.
       PROCEDURE DIVISION.
           SORT TE ON ASCENDING KEY TK (1)
           DISPLAY TT
           STOP RUN.
      *>--- test
      *> id: g2-sort-table-cd-no-key-anywhere
      *> rules: [2002-SR-14.8.36.2-15]
      *> portable: unverified
      *>---
      *> §2002:14.8.36.2 SR15 - "The KEY phrase may be omitted only if
      *> the description of the table referenced by data-name-2
      *> contains a KEY phrase."
      *> Leg: CTAB (a table in a record under an output CD) has no KEY
      *> phrase in its OCCURS clause and SORT CTAB writes none: refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2SRTN1.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD COUT FOR OUTPUT.
       01 CREC.
          05 CTAB OCCURS 3 TIMES.
             10 CK PIC 9.
       PROCEDURE DIVISION.
       MAIN.
           MOVE 3 TO CK(1) MOVE 1 TO CK(2) MOVE 2 TO CK(3)
           SORT CTAB
           STOP RUN.
      *>--- test
      *> id: g2-sort-table-cd-occurs-key
      *> rules: [2002-SR-14.8.36.2-15]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:14.8.36.2 SR15 - "The KEY phrase may be omitted only if
      *> the description of the table referenced by data-name-2
      *> contains a KEY phrase." The granted form: SORT data-name-2
      *> with no KEY phrase, the tables lying in a record under an
      *> output CD (§2002:A.1.2.2 SR9), a reach the 2023 text has no
      *> CD for. The CD facility is obsolete (COBOL0903 warning).
      *> §2002:14.8.36.3 GR20 "If the KEY phrase is not specified, the
      *> sequence is determined by the KEY phrase in the data
      *> description entry of the table referenced by data-name-2."
      *>   CTAB ASCENDING KEY CK: CK 3,1,2 / CV C,A,B -> SORTED=ABC
      *>   CT2 DESCENDING KEY DK: DK 1,3,2 / DV P,R,Q -> SORTED=RQP
      *>   (GR18b: the higher key value has the lower occurrence)
      *> Fails if the KEY-less SORT of a CD table is refused, or if the
      *> sequence ignores the OCCURS KEY phrase or its direction.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2SRT01.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD COUT FOR OUTPUT.
       01 CREC.
          05 CTAB OCCURS 3 TIMES ASCENDING KEY CK.
             10 CK PIC 9.
             10 CV PIC X.
          05 CT2 OCCURS 3 TIMES DESCENDING KEY DK.
             10 DK PIC 9.
             10 DV PIC X.
       PROCEDURE DIVISION.
       MAIN.
           MOVE 3 TO CK(1) MOVE 1 TO CK(2) MOVE 2 TO CK(3)
           MOVE "C" TO CV(1) MOVE "A" TO CV(2) MOVE "B" TO CV(3)
           MOVE 1 TO DK(1) MOVE 3 TO DK(2) MOVE 2 TO DK(3)
           MOVE "P" TO DV(1) MOVE "R" TO DV(2) MOVE "Q" TO DV(3)
           SORT CTAB
           DISPLAY "SORTED=" CV(1) CV(2) CV(3)
           SORT CT2
           DISPLAY "SORTED=" DV(1) DV(2) DV(3)
           GOBACK.
       END PROGRAM G2SRT01.
