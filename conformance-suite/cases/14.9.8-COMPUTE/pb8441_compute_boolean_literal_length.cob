*>--- conformance-case
*> id: pb8441_compute_boolean_literal_length
*> rules: [GR-14.9.8.4-3, 2014-GR-14.9.7.3-3, 2002-GR-14.8.7.3-3]
*> accept: {from: 2002}
*> source-format: free
*> portable: unverified
*>---
*> §2023:14.9.8.4 GR3 (§2014:14.9.7.3 GR3, §2002:14.8.7.3 GR3): "The
*> number of boolean positions in the value resulting from the
*> evaluation of boolean-expression-1 is the number of boolean
*> positions in the largest boolean item referenced in the
*> expression." A boolean item is a data item of category boolean, so
*> a literal does not count. The value is then stored in R8, eight
*> positions, with boolean zeros to the right.
*> DERIVATION. P2 is 01, P5 is 10100.
*> 1 P2 B-OR B"10100": 01000 or 10100 = 11100, the largest item is P2,
*>   two positions: 11.
*> 2 B-NOT of it: 00011, two positions: 00.
*> 3 P2 B-OR P5: the largest item is P5, five positions: 11100.
*> 4 B"01" B-OR B"10100": no item is referenced, so GR3 gives no
*>   number and the length is §2023:8.8.2 rule 10's, five: 11100.
*> The determination is D-COMPUTE-BOOLEAN-LENGTH of the conformance
*> statement of WiseOwl COBOL (kb/Work PB8441).
PROGRAM-ID. P8441B.
DATA DIVISION. WORKING-STORAGE SECTION.
01 P2 PIC 1(2) VALUE B"01".
01 P5 PIC 1(5) VALUE B"10100".
01 R8 PIC 1(8).
PROCEDURE DIVISION.
    COMPUTE R8 = P2 B-OR B"10100". DISPLAY "1 " R8.
    COMPUTE R8 = B-NOT (P2 B-OR B"10100"). DISPLAY "2 " R8.
    COMPUTE R8 = P2 B-OR P5. DISPLAY "3 " R8.
    COMPUTE R8 = B"01" B-OR B"10100". DISPLAY "4 " R8.
    STOP RUN.
END PROGRAM P8441B.
