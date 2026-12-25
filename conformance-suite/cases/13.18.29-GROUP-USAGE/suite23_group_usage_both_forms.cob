      *>--- conformance-case
      *> id: suite23_group_usage_both_forms
      *> rules: [FMT-13.18.29.2, SR-13.18.29.3-2, SR-13.18.29.3-3,
      *>    FMT-13.16.2, GR-13.18.29.4-3, 2014-SR-13.18.29.2-2,
      *>    2014-SR-13.18.29.2-3, 2014-GR-13.18.29.3-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:13.18.29.2: GROUP-USAGE IS BIT or NATIONAL, IS left out
      *> in one of each. §2023:13.18.29.3 SR2 and SR3: "USAGE BIT may
      *> be implicitly specified" for the subject, and USAGE NATIONAL
      *> too: BH and NH have it from the USAGE clause of their group.
      *> The items of BJ and NJ have no USAGE clause, and the groups
      *> BK and NK have no clause at all: the clause of the outer
      *> group implies theirs.
      *> Every group is treated as one elementary item (§2023:
      *> 13.18.29.4 GR1b, GR2b): a shorter value is filled with zero
      *> bits or national spaces, and LENGTH counts boolean or
      *> national positions.
      *> Fails if a form or an implied usage is refused, or a group is
      *> filled or counted as an alphanumeric one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S23GUSE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  BG USAGE BIT.
           05  BH GROUP-USAGE IS BIT.
               10  BA PIC 1(3).
               10  BB PIC 1(9).
       01  BJ GROUP-USAGE BIT.
           05  BK.
               10  BC PIC 1(3).
               10  BD PIC 1(9).
       01  NG USAGE NATIONAL.
           05  NH GROUP-USAGE NATIONAL.
               10  NA PIC N(2).
               10  NB PIC N(3).
       01  NJ GROUP-USAGE IS NATIONAL.
           05  NK.
               10  NC PIC N(2).
               10  ND PIC N(3).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE B"1111" TO BH.
           MOVE B"1111" TO BJ.
           IF BA = B"111" AND BB = B"100000000"
               DISPLAY "IS BIT FILLED"
           ELSE
               DISPLAY "IS BIT WRONG"
           END-IF.
           IF BC = B"111" AND BD = B"100000000"
               DISPLAY "BIT FILLED"
           ELSE
               DISPLAY "BIT WRONG"
           END-IF.
           IF FUNCTION LENGTH (BH) = 12 AND FUNCTION LENGTH (BK) = 12
               DISPLAY "TWELVE BOOLEAN POSITIONS"
           ELSE
               DISPLAY "BIT LENGTH WRONG"
           END-IF.
           MOVE ALL N"*" TO NH.
           MOVE ALL N"*" TO NJ.
           MOVE N"abc" TO NH.
           MOVE N"abc" TO NJ.
           IF NA = N"ab" AND NB = N"c  "
               DISPLAY "NATIONAL FILLED"
           ELSE
               DISPLAY "NATIONAL WRONG"
           END-IF.
           IF NC = N"ab" AND ND = N"c  "
               DISPLAY "IS NATIONAL FILLED"
           ELSE
               DISPLAY "IS NATIONAL WRONG"
           END-IF.
           IF FUNCTION LENGTH (NH) = 5 AND FUNCTION LENGTH (NK) = 5
               DISPLAY "FIVE NATIONAL POSITIONS"
           ELSE
               DISPLAY "NATIONAL LENGTH WRONG"
           END-IF.
           STOP RUN.
