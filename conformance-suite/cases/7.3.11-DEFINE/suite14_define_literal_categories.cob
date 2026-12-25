      *>--- conformance-case
      *> id: suite14_define_literal_categories
      *> rules: [GR-7.3.11.4-8, 2002-GR-7.2.9.3-7, 2014-GR-7.3.9.3-1,
      *>    2014-GR-7.3.9.3-7, 2002-GR-7.2.9.3-1, GR-7.3.11.4-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> A compilation variable references the literal of its DEFINE
      *> directive, whatever the category of the literal (§2014:7.3.9.3
      *> GR7, §2023:7.3.11.4 GR8). Each name equals its own literal and
      *> differs from another literal of the category. The character that
      *> X"41" stands for is the implementor's, so HEX is compared with
      *> hexadecimal literals.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14DFLC.
       PROCEDURE DIVISION.
       MAIN-P.
       >>DEFINE NUM AS 3
       >>DEFINE FRC AS 1.5
       >>DEFINE ALN AS "ABC"
       >>DEFINE NAT AS N"AB"
       >>DEFINE BOO AS B"10"
       >>DEFINE HEX AS X"41"
       >>IF NUM = 3 AND NOT NUM > 3
           DISPLAY "NUM=3".
       >>ELSE
           DISPLAY "NUM-WRONG".
       >>END-IF
       >>IF FRC = 1.5 AND NOT FRC = 1
           DISPLAY "FRC=1.5".
       >>ELSE
           DISPLAY "FRC-WRONG".
       >>END-IF
       >>IF ALN = "ABC" AND ALN NOT = "ABD"
           DISPLAY "ALN=ABC".
       >>ELSE
           DISPLAY "ALN-WRONG".
       >>END-IF
       >>IF NAT = N"AB" AND NAT NOT = N"AC"
           DISPLAY "NAT=AB".
       >>ELSE
           DISPLAY "NAT-WRONG".
       >>END-IF
       >>IF BOO = B"10" AND BOO NOT = B"01"
           DISPLAY "BOO=10".
       >>ELSE
           DISPLAY "BOO-WRONG".
       >>END-IF
       >>IF HEX = X"41" AND HEX NOT = X"42"
           DISPLAY "HEX=X41".
       >>ELSE
           DISPLAY "HEX-WRONG".
       >>END-IF
           STOP RUN.
