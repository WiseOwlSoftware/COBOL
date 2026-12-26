      *>--- conformance-case
      *> id: replace-order-and-case-of-the-comparison-85
      *> rules: [1985-GR-XII.3.4-6, 1985-GR-III.2-p331, 1985-GR-III.2-L4.3]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:XII.3.4 GR6b: "Each lowercase letter is equivalent to the
      *> corresponding uppercase letter as specified for the COBOL
      *> character set."
      *> §1985:XII.3.4 GR6c: "the comparison is repeated with each next
      *> successive occurrence of pseudo-text-1, until either a match is
      *> found or there is no next successive occurrence of
      *> pseudo-text-1"
      *> §1985:XII.3.4 GR6e: "The comparison cycle starts again with the
      *> first occurrence of pseudo-text-1."
      *> Line 1: tag-x matches the operand TAG-X, and TAG-Y the operand
      *> tag-y: XX, YY (b).
      *> Line 2: TAG-P TAG-Q could match two operands. ==TAG-P== stands
      *> first, so it alone is replaced, by PP, and TAG-Q, which matches
      *> none by itself, stays: QQ (c).
      *> Line 3: five TAG-Z. The operand is two of them, so the first
      *> two match, then the comparison starts again with the third, and
      *> the fifth stays: 22, 22, ZZ (e). The names are data-names too,
      *> whose old values a compiler that misses a match would show.
      *> Lines 4 and 5: the separator comma and the separator semicolon
      *> of pseudo-text-1 each match a space of the program (b).
      *> Line 6: the TAG-B that replaces TAG-A is not compared again,
      *> and after the match of the operand TAG-B the comparison starts
      *> again with TAG-A: ob, BB, ob (e). Pairs applied one after the
      *> other give BBBBBB.
      *> Line 7: the equivalence holds "Except when used in nonnumeric
      *> literals" (§1985:III.2): the literal "zq" is not the operand
      *> "ZQ" and stays, the literal "ZQ" is replaced.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RPLORDER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TAG-X PIC X(2) VALUE "ox".
       01  TAG-Y PIC X(2) VALUE "oy".
       01  TAG-P PIC X(2) VALUE "op".
       01  TAG-Q PIC X(2) VALUE "QQ".
       01  TAG-Z PIC X(2) VALUE "ZZ".
       01  TAG-S PIC X(2) VALUE "os".
       01  TAG-T PIC X(2) VALUE "ot".
       01  TAG-A PIC X(2) VALUE "oa".
       01  TAG-B PIC X(2) VALUE "ob".
       PROCEDURE DIVISION.
           REPLACE ==TAG-X== BY =="XX"==
                   ==tag-y== BY =="YY"==
                   ==TAG-P== BY =="PP"==
                   ==TAG-P TAG-Q== BY =="LATER"==
                   ==TAG-Z TAG-Z== BY =="22"==
                   ==TAG-S, TAG-T== BY =="ST"==
                   ==TAG-T; TAG-S== BY =="TS"==
                   ==TAG-A== BY ==TAG-B==
                   ==TAG-B== BY =="BB"==
                   =="ZQ"== BY =="FOLDED"==.
       M-P.
           DISPLAY tag-x TAG-Y.
           DISPLAY TAG-P TAG-Q.
           DISPLAY TAG-Z TAG-Z TAG-Z TAG-Z TAG-Z.
           DISPLAY TAG-S TAG-T.
           DISPLAY TAG-T TAG-S.
           DISPLAY TAG-A TAG-B TAG-A.
           DISPLAY "zq" "ZQ".
           STOP RUN.
