      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g2-sign-cd-record-precedence
      *> rules: [2002-GR-13.16.50.3-1, 2002-GR-13.16.50.3-2, 2002-GR-13.16.50.3-3]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> SIGN clauses in a record description entry following a CD
      *> entry (§2002:A.1.1.2: data description entries of 13.14).
      *> Layout of CDREC (positions): S1 1-4, S2 5-8, S3 9-11, U2 12-14.
      *> §2002:13.16.50.3 GR1 - the group's SIGN TRAILING SEPARATE
      *> applies "for each numeric item subordinate to the group", and
      *> "applies only to numeric items whose picture character-string
      *> contains the symbol 'S'": S2 is "012-" / "012+" (GR6a: a
      *> separate trailing character; GR6b: '+' and '-'), length 4;
      *> unsigned U2 is untouched, "012", length 3.  CDREC is 14.
      *> §2002:13.16.50.3 GR2 - G1's SIGN LEADING SEPARATE "takes
      *> precedence for that subordinate group item": S1 is "-012".
      *> §2002:13.16.50.3 GR3 - S3's own SIGN LEADING (no SEPARATE)
      *> "takes precedence for that elementary entry": length 3 (no
      *> separate character), its trailing digits "12" carry no sign
      *> and the sign rides on the leading digit (GR5a), so the leading
      *> character differs between -12 and +12 while the value
      *> compares as -12.  The overpunch itself is implementor-defined
      *> (GR5b) and is not printed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2SGN02.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N2 PIC 99.
       01  NEG-CH PIC X.
       01  POS-CH PIC X.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS TL
           STATUS KEY IS SK
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SD1.
       01  CDREC SIGN IS TRAILING SEPARATE.
           05 G1 SIGN IS LEADING SEPARATE.
              10 S1 PIC S9(3).
           05 S2 PIC S9(3).
           05 S3 PIC S9(3) SIGN IS LEADING.
           05 U2 PIC 9(3).
       PROCEDURE DIVISION.
       P-PARA.
           MOVE -12 TO S1 S2 S3
           MOVE 12 TO U2
           MOVE FUNCTION LENGTH(CDREC) TO N2
           DISPLAY "CDREC LEN=" N2
           DISPLAY "S1=[" CDREC(1:4) "]"
           DISPLAY "S2=[" CDREC(5:4) "]"
           MOVE FUNCTION LENGTH(S2) TO N2
           DISPLAY "S2 LEN=" N2
           MOVE FUNCTION LENGTH(U2) TO N2
           DISPLAY "U2=[" CDREC(12:3) "] LEN=" N2
           MOVE FUNCTION LENGTH(S3) TO N2
           DISPLAY "S3 LEN=" N2 " TAIL=[" CDREC(10:2) "]"
           IF S3 = -12
               DISPLAY "S3 = -12"
           ELSE
               DISPLAY "S3 WRONG VALUE"
           END-IF
           MOVE CDREC(9:1) TO NEG-CH
           MOVE 12 TO S3
           MOVE CDREC(9:1) TO POS-CH
           IF NEG-CH NOT = POS-CH
               DISPLAY "S3 LEADING SIGN"
           ELSE
               DISPLAY "S3 NO LEADING SIGN"
           END-IF
           DISPLAY "S3 TAIL=[" CDREC(10:2) "]"
           MOVE 12 TO S2
           DISPLAY "S2=[" CDREC(5:4) "]"
           GOBACK.
       END PROGRAM G2SGN02.
      *>--- test
      *> id: g2-sign-cd-default-sign
      *> rules: [2002-GR-13.16.50.3-4]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:13.16.50.3 GR4 - "A numeric item whose picture
      *> character-string contains the symbol 'S', and to which no SIGN
      *> clause applies, has an operational sign. ... The implementor
      *> shall specify the position and representation of the
      *> operational sign." N1 is such an item in a record under a CD
      *> (§2002:A.1.1.2 "A record description consists of a set of data
      *> description entries"); no SIGN clause is written on N1 or on
      *> CDREC. The implementor's specification is
      *> docs/conformance/7/DOC-A.1-177.md: the sign is FUSED onto the
      *> TRAILING digit position and, under the default
      *> --sign-encoding ibm, positive 0-9 are {ABCDEFGHI and negative
      *> 0-9 are }JKLMNOPQR.
      *> DERIVATION.
      *>  LEN 3: the fused sign adds no character position to S9(3).
      *>  -12 => digits 012, trailing 2 negative => "01K"; +12 => "01B";
      *>  -123 => "12L".
      *>  TRL SAME: N1 holds the same bytes as T1 SIGN IS TRAILING (the
      *>  documented position); LDG DIFFER: unlike L1 SIGN IS LEADING.
      *>  "has an operational sign": N1 = -12 moved to E1 PIC -999 shows
      *>  "-012" (the editing sign '-' prints '-' for a negative value,
      *>  §2002:13.16.38.4 GR5 and Table 9; alignment and zero fill
      *>  §2002:14.8.24.3 GR4b), and
      *>  ADD 1 to -12 gives -11 => "01J".
      *> Each leg fails if the sign is dropped, made separate, placed
      *> leading, or encoded with another table.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2SGN06.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  E1 PIC -999.
       01  K1 PIC 9.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS TL
           STATUS KEY IS SK
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SD1.
       01  CDREC.
           05 N1 PIC S9(3).
           05 T1 PIC S9(3) SIGN IS TRAILING.
           05 L1 PIC S9(3) SIGN IS LEADING.
       PROCEDURE DIVISION.
           MOVE FUNCTION LENGTH(N1) TO K1
           DISPLAY "LEN " K1
           MOVE -12 TO N1 T1 L1
           DISPLAY "NEG [" CDREC(1:3) "]"
           IF CDREC(1:3) = CDREC(4:3)
              DISPLAY "TRL SAME"
           ELSE
              DISPLAY "TRL DIFFER"
           END-IF
           IF CDREC(1:3) = CDREC(7:3)
              DISPLAY "LDG SAME"
           ELSE
              DISPLAY "LDG DIFFER"
           END-IF
           MOVE N1 TO E1
           DISPLAY "VAL [" E1 "]"
           ADD 1 TO N1
           DISPLAY "ADD [" CDREC(1:3) "]"
           MOVE 12 TO N1
           DISPLAY "POS [" CDREC(1:3) "]"
           MOVE -123 TO N1
           DISPLAY "NEG3 [" CDREC(1:3) "]"
           GOBACK.
       END PROGRAM G2SGN06.
      *>--- test
      *> id: g2-sign-cd-record-subject
      *> rules: [2002-SR-13.16.50.2-1]
      *> portable: unverified
      *>---
      *> §2002:13.16.50.2 SR1 - "The SIGN clause may be specified only
      *> for: ... a numeric data or screen description entry whose picture
      *> character-string contains the symbol 'S' ..." In a record under a
      *> CD (§2002:A.1.1.2), U1 PIC 9(3) is numeric with no 'S' and X1
      *> PIC X(3) is not numeric, so the SIGN clause on each is refused
      *> (COBOL2422). The accepted subjects are g2-sign-cd-record.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2SGN04.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS TL
           STATUS KEY IS SK
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SD1.
       01  CDREC.
           05 U1 PIC 9(3) SIGN IS LEADING.
           05 X1 PIC X(3) SIGN IS TRAILING.
       PROCEDURE DIVISION.
           STOP RUN.
      *>--- test
      *> id: g2-sign-cd-record
      *> rules: [2002-SR-13.16.50.2-1, 2002-GR-13.16.50.3-5, 2002-GR-13.16.50.3-6, 2002-GR-13.16.50.3-7]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> The SIGN clause on the data description entries of a record
      *> under a CD (§2002:A.1.1.2 "A record description consists of a set
      *> of data description entries").
      *> §2002:13.16.50.2 SR1 - "The SIGN clause may be specified only
      *> for: ... a numeric data or screen description entry whose picture
      *> character-string contains the symbol 'S' ... an alphanumeric group
      *> item, national group item, or strongly-typed group item." Every
      *> SIGN below is on a granted subject: S9(3) entries L1 T1 LS1 TS1
      *> R1 and the alphanumeric group GN in the CD record; the national
      *> group GNN sits in working storage, since the communications
      *> facility omits national data (§2002:A NOTE "Support for data of
      *> classes boolean and national and exception handling are
      *> intentionally omitted from the obsolete communications
      *> facility."); the strong
      *> type SU is used by SGW in working storage, since a strongly-typed
      *> item may not sit in a CD record (§2002:13.16.55.2 SR4, SR6: it is
      *> level 1 only and never implicitly redefined, and §2002:A.1.1.2
      *> records under a CD implicitly redefine). Compiling and running is the
      *> accepted leg; the refusal of PIC 9 and PIC X subjects is
      *> g2-sign-cd-record-subject.
      *> §2002:13.16.50.3 GR5a "The operational sign is presumed to be
      *> associated with the leading (or, respectively, trailing) digit
      *> position": L1 and T1 are 3 positions (LEN), +12 and -12 leave the
      *> other digit positions "12" / "01" alike (L1-REST, T1-REST) and
      *> differ in the leading / trailing position (L1-SIGNPOS,
      *> T1-SIGNPOS). b) leaves the sign characters to the implementor, so
      *> no sign character of L1 or T1 is pinned.
      *> §2002:13.16.50.3 GR6a the separate sign is a character position
      *> that is not a digit position, so LS1 TS1 G1 NN1 SS are 4 positions
      *> (LEN; FUNCTION LENGTH per §2002:15.39.3 RV2 / RV3); b) the signs
      *> are '+' and '-': SEP [-012][012-][-012], POS [+012][012+].
      *> G1, NN1 and SS take their group's clause (§2002:13.16.50.3 GR1).
      *> §2002:13.16.50.3 GR7 - conversion for comparison and computation
      *> is automatic: LS1 -12 vs TS1 +12 unequal (CMP1 NE), L1 -12 vs LS1
      *> -12 equal (CMP2 EQ), R1 = L1 + TS1 + G1 = -36 shown as "-036",
      *> then R1 - NN1 = -36 - (-12) = -24 shown as "-024".
      *> Each leg fails if the sign is misplaced, made a digit position,
      *> dropped from a group, or not converted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2SGN03.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  SU TYPEDEF STRONG SIGN IS LEADING SEPARATE.
           05 SS PIC S9(3).
       01  SGW TYPE SU.
       01  GNN GROUP-USAGE NATIONAL SIGN IS TRAILING SEPARATE.
           05 NN1 PIC S9(3) USAGE NATIONAL.
       01  LP PIC X(3).
       01  TP PIC X(3).
       01  K1 PIC 9.
       01  K2 PIC 9.
       01  K3 PIC 9.
       01  K4 PIC 9.
       01  K5 PIC 9.
       01  K6 PIC 9.
       01  K7 PIC 9.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS TL
           STATUS KEY IS SK
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SD1.
       01  CDREC.
           05 L1 PIC S9(3) SIGN IS LEADING.
           05 T1 PIC S9(3) SIGN IS TRAILING.
           05 LS1 PIC S9(3) SIGN IS LEADING SEPARATE.
           05 TS1 PIC S9(3) SIGN IS TRAILING SEPARATE CHARACTER.
           05 GN SIGN IS LEADING SEPARATE.
              10 G1 PIC S9(3).
           05 R1 PIC S9(3) SIGN IS LEADING SEPARATE.
       PROCEDURE DIVISION.
           MOVE 12 TO L1 T1
           MOVE CDREC(1:3) TO LP
           MOVE CDREC(4:3) TO TP
           MOVE -12 TO L1 T1 LS1 TS1 G1 NN1 SS OF SGW
           MOVE FUNCTION LENGTH(L1) TO K1
           MOVE FUNCTION LENGTH(T1) TO K2
           MOVE FUNCTION LENGTH(LS1) TO K3
           MOVE FUNCTION LENGTH(TS1) TO K4
           MOVE FUNCTION LENGTH(G1) TO K5
           MOVE FUNCTION LENGTH(NN1) TO K6
           MOVE FUNCTION LENGTH(SS OF SGW) TO K7
           DISPLAY "LEN " K1 " " K2 " " K3 " " K4 " " K5 " " K6 " " K7
           DISPLAY "L1-REST [" CDREC(2:2) "][" LP(2:2) "]"
           IF CDREC(1:1) NOT = LP(1:1)
              DISPLAY "L1-SIGNPOS DIFFER"
           ELSE
              DISPLAY "L1-SIGNPOS SAME"
           END-IF
           DISPLAY "T1-REST [" CDREC(4:2) "][" TP(1:2) "]"
           IF CDREC(6:1) NOT = TP(3:1)
              DISPLAY "T1-SIGNPOS DIFFER"
           ELSE
              DISPLAY "T1-SIGNPOS SAME"
           END-IF
           DISPLAY "SEP [" CDREC(7:4) "][" CDREC(11:4) "]["
                   CDREC(15:4) "]"
           MOVE 12 TO LS1 TS1
           DISPLAY "POS [" CDREC(7:4) "][" CDREC(11:4) "]"
           MOVE -12 TO LS1
           IF LS1 = TS1
              DISPLAY "CMP1 EQ"
           ELSE
              DISPLAY "CMP1 NE"
           END-IF
           IF L1 = LS1
              DISPLAY "CMP2 EQ"
           ELSE
              DISPLAY "CMP2 NE"
           END-IF
           MOVE -12 TO TS1
           COMPUTE R1 = L1 + TS1 + G1
           DISPLAY "SUM [" CDREC(19:4) "]"
           COMPUTE R1 = R1 - NN1
           DISPLAY "SUM2 [" CDREC(19:4) "]"
           GOBACK.
       END PROGRAM G2SGN03.
      *>--- test
      *> id: g2-sign-cd-record-usage
      *> rules: [2002-SR-13.16.50.2-2]
      *> portable: unverified
      *>---
      *> §2002:13.16.50.2 SR2 - "The usage of an elementary item for
      *> which the SIGN clause is specified shall be display or
      *> national." The entries of a record under a CD are ordinary data
      *> description entries (§2002:A.1.1.2 "A record description
      *> consists of a set of data description entries"), so the rule
      *> reaches them. C1 is an elementary S9(3) item of usage COMP
      *> (computational, neither display nor national) that specifies
      *> SIGN LEADING SEPARATE in the CD record: refused (COBOL2422) at
      *> line 28. The accepted display-usage subjects of the same CD
      *> record are g2-sign-cd-record and g2-sign-cd-default-sign.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2SGN05.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS TL
           STATUS KEY IS SK
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SD1.
       01  CDREC.
           05 C1 PIC S9(3) COMP SIGN IS LEADING SEPARATE.
           05 D1 PIC S9(3) SIGN IS LEADING SEPARATE.
       PROCEDURE DIVISION.
           STOP RUN.
