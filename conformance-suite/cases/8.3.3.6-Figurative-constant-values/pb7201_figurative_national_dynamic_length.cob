*>--- conformance-case
*> id: pb7201_figurative_national_dynamic_length
*> rules: [GR-8.3.3.6.4-1, GR-8.3.3.6.4-3, GR-8.3.3.6.4-6,
*>    GR-8.3.3.6.4-7, GR-8.5.1.10.1-p1, GR-8.5.1.10.4-p2,
*>    2014-GR-8.5.1.7-p1, 2014-GR-13.18.19.3-1]
*> accept: {from: 2014}
*> requires: [A.4.5]
*> source-format: free
*> portable: unverified
*>---
      *> kb/Work PB7201 - a figurative constant MOVEd into a DYNAMIC LENGTH national item is a national value.
      *> ISO 8.3.3.6.4 GR1: "When a figurative constant is used in a context requiring national characters, the
      *>   figurative constant represents a national character value."  (cite.py --check: OK GR1; the same text is §2014:8.3.1.2.5.3 GR1, OK)
      *> GR7: "If the context of the figurative constant requires national characters, the national program
      *>   collating sequence is used; otherwise, the alphanumeric program collating sequence is used."
      *>   (cite.py --check: OK GR7; GR6 says the same of HIGH-VALUE)
      *> GR3 b): "When a figurative constant is other than ALL literal-1, the length of the string is one
      *>   character." c) for ALL literal-1 "The length of the string is the length of literal-1." A dynamic-length
      *>   item is not a fixed-length one, so GR2's repetition does not apply (cite.py --check: OK GR3).
      *> The alphanumeric sequence AL orders "B" first and the national one NAL orders "C" first, so LOW-VALUE is
      *> "B" in an alphanumeric context and "C" in a national one; a national receiver that took the alphanumeric
      *> sequence shows "B".
      *> WHY EACH LEG CAN FAIL:
      *>  MD    - MOVE LOW-VALUE to a PIC N DYNAMIC LENGTH item: "C", one character. The alphanumeric fill gives "B".
      *>  MDX   - the alphanumeric control, PIC X DYNAMIC LENGTH: "B".
      *>  MF    - the fixed-length national control, PIC N(3): "CCC".
      *>  ID    - INITIALIZE ... REPLACING NATIONAL DATA BY LOW-VALUE, the same store: "C".
      *>  MT    - a dynamic-length national item subordinate to an OCCURS table entry: "C".
      *>  HV    - MOVE HIGH-VALUE: one character, equal to HIGH-VALUE in the national relation that follows.
      *>  SP/ZE/QU - SPACE, ZERO, QUOTE: one national space, "0", quotation mark (GR1's representation).
      *>  AL/ALN - ALL "xy" and ALL N"xy": the literal once, "xy" (GR3 c).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7201DYN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. X
           PROGRAM COLLATING SEQUENCE FOR ALPHANUMERIC IS AL
                                      FOR NATIONAL IS NAL.
       SPECIAL-NAMES.
           ALPHABET AL IS "B" "A" "C"
           ALPHABET NAL FOR NATIONAL IS N"CAB".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D PIC N DYNAMIC LENGTH.
       01 DX PIC X DYNAMIC LENGTH.
       01 F PIC N(3).
       01 T.
          05 TE OCCURS 3.
             10 TD PIC N DYNAMIC LENGTH.
       01 I PIC 9 VALUE 2.
       PROCEDURE DIVISION.
           MOVE LOW-VALUE TO D. DISPLAY "MD=[" D "]".
           MOVE LOW-VALUE TO DX. DISPLAY "MDX=[" DX "]".
           MOVE LOW-VALUE TO F. DISPLAY "MF=[" F "]".
           MOVE N"Q" TO D.
           INITIALIZE D REPLACING NATIONAL DATA BY LOW-VALUE.
           DISPLAY "ID=[" D "]".
           MOVE LOW-VALUE TO TD(I). DISPLAY "MT=[" TD(I) "]".
           MOVE HIGH-VALUE TO D.
           IF D = HIGH-VALUE DISPLAY "HV=Y" ELSE DISPLAY "HV=N" END-IF.
           MOVE SPACE TO D. DISPLAY "SP=[" D "]".
           MOVE ZERO TO D. DISPLAY "ZE=[" D "]".
           MOVE QUOTE TO D. DISPLAY "QU=[" D "]".
           MOVE ALL "xy" TO D. DISPLAY "AL=[" D "]".
           MOVE ALL N"xy" TO D. DISPLAY "ALN=[" D "]".
           STOP RUN.
