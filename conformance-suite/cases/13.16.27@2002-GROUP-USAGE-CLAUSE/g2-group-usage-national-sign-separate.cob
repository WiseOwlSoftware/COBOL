      *>--- conformance-case
      *> id: g2-group-usage-national-sign-separate
      *> rules: [SR-13.18.29.3-3, 2002-SR-13.16.27.2-3,
      *>    2014-SR-13.18.29.2-3, GR-13.18.40.4-14,
      *>    2014-GR-13.18.40.3-13, 2002-GR-13.16.38.3-13,
      *>    2002-GR-13.16.50.3-1, 2014-GR-13.18.52.3-1,
      *>    GR-13.18.52.4-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:13.16.27.2 SR3: "Any signed numeric data items shall be
      *> described with the SIGN IS SEPARATE clause" under GROUP-USAGE
      *> NATIONAL. N takes SIGN IS LEADING SEPARATE from its group
      *> (§2002:13.16.50.3 GR1: the clause specifies the sign "for
      *> each numeric item subordinate to the group to which it
      *> applies"); M writes its own
      *> TRAILING SEPARATE; U is unsigned. All conform, so the program
      *> compiles and runs. A separate sign is a character of its own:
      *> N is -012 (leading), M is 007+ (trailing), U is 005, and the
      *> national group G is those eleven national characters. Each is
      *> compared, not shown (a national item's device form is the
      *> implementor's); reference modification of a national numeric
      *> item is allowed (§2002:8.4.2.3.2 SR1).
      *> §2023:13.18.29.3 SR3 keeps the rule. Fails if a separate sign
      *> under a national group is refused, or is not a national
      *> character of the group.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2GUNSS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G GROUP-USAGE NATIONAL SIGN IS LEADING SEPARATE.
           05 H.
              10 N PIC S9(3) VALUE -12.
           05 M PIC S9(3) SIGN IS TRAILING SEPARATE VALUE 7.
           05 U PIC 9(3) VALUE 5.
       PROCEDURE DIVISION.
       MAIN-P.
           IF N = -12 AND N(1:1) = N"-" AND FUNCTION LENGTH(N) = 4
               DISPLAY "N OK" ELSE DISPLAY "N BAD" END-IF
           IF M = 7 AND M(4:1) = N"+" AND FUNCTION LENGTH(M) = 4
               DISPLAY "M OK" ELSE DISPLAY "M BAD" END-IF
           IF U = 5 AND FUNCTION LENGTH(U) = 3
               DISPLAY "U OK" ELSE DISPLAY "U BAD" END-IF
           IF G = N"-012007+005"
               DISPLAY "G OK" ELSE DISPLAY "G BAD" END-IF
           STOP RUN.
