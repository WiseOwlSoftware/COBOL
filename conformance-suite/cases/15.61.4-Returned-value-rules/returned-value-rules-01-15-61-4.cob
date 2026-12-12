      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb4859_even_median_beside_a_binary64_argument_is_the_binary64_mean
      *> rules: [RV-15.61.4-2]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB4859 (the DISPLAY and fixed-point-neighbour arms of PB4753 and PB4827): an even-count MEDIAN returns "the arithmetic
      *> mean of the two middle values" (ISO 15.61.4 2), a NEW value, which 15.4.1 leaves under native arithmetic to the implementor as
      *> "an implementor-defined approximation of the value of that expression"; the determination (docs/CONFORMANCE.md DOC-A.1-92b)
      *> is that a binary64 operand puts the equivalent expression in binary64, whatever channel reads it; the operands of the mean
      *> are the two MIDDLE values only, so a binary64 elsewhere in the list changes nothing (pb65_selection_mixed_carriers T12). The
      *> mean was the exact mean of the float's SDIDI lift when a fixed-point item was the other middle, and on DISPLAY of two
      *> binary64 middles it was the SDIDI mean of their approximations, where COMPUTE gave the binary64 mean.
      *> F = the double of 0.1, G = the double of 0.2, M = 0.5 in a PIC 9V9(20) item. Values by Python floats:
      *>   B1  DISPLAY MEDIAN (F G)   (0.1 + 0.2) / 2 = 0.15000000000000002 (0.1 + 0.2 is 0.30000000000000004)
      *>   B2  COMPUTE R = MEDIAN (F G) into 9V9(20), no ROUNDED so truncated at 20 places: the double 0.15000000000000002 is
      *>       0.1500000000000000222044604925031308..., so 0.15000000000000002220
      *>   C1  DISPLAY MEDIAN (F M)   (0.1 + 0.5) / 2 = 0.3 (the exact mean of the lifts, .30000000000000000277..., is the wrong value)
      *>   C2  COMPUTE R = MEDIAN (F M) into 9V9(20): the double 0.3 is 0.299999999999999988897769753748..., so 0.29999999999999998889
      *>   C3  COMPUTE D = MEDIAN (F M) into a FLOAT-LONG item, DISPLAY D: the double 0.3, shown 0.3
      *>   X1  DISPLAY MEDIAN ((F + 0) M): an arithmetic expression over a binary64 item is binary64, so its middle is a binary64 one: 0.3
      *>   X2  COMPUTE R = MEDIAN ((F + 0) M) into 9V9(20): 0.29999999999999998889, the value X1 shows (review R1-1: DISPLAY described the
      *>       expression by its SDIDI lift and showed the exact mean)
      *>   X3  DISPLAY MEDIAN ((F + 0) (G + 0)): 0.15000000000000002 as B1
      *>   E1  DISPLAY MEDIAN (F M N) with N = 0.7: an odd count SELECTS the middle value M, whole: 0.50000000000000000000
      *>   S1-S4 (review R2-1) T = 0.1 in 9V9(20); the double of 0.1 is 0.1000000000000000055511..., so it is the LARGER: a binary64 the program
      *>       computed (F + 0) orders by its exact value on DISPLAY as on COMPUTE, not by its shortest image 0.1 (a tie with T):
      *>   S1  DISPLAY MAX ((T) (F + 0)) selects the double, shown 0.1;  S2  COMPUTE R = the same: 0.10000000000000000555
      *>   S3  DISPLAY MIN ((F + 0) T) selects T: 0.10000000000000000000;  S4  COMPUTE R = the same: 0.10000000000000000000
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4859MED.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 F USAGE FLOAT-LONG VALUE 0.1.
       01 G USAGE FLOAT-LONG VALUE 0.2.
       01 D USAGE FLOAT-LONG.
       01 M PIC 9V9(20) VALUE 0.5.
       01 N PIC 9V9(20) VALUE 0.7.
       01 R PIC 9V9(20).
       01 T PIC 9V9(20) VALUE 0.1.
       PROCEDURE DIVISION.
           DISPLAY "B1 " FUNCTION MEDIAN (F G)
           COMPUTE R = FUNCTION MEDIAN (F G)
           DISPLAY "B2 " R
           DISPLAY "C1 " FUNCTION MEDIAN (F M)
           COMPUTE R = FUNCTION MEDIAN (F M)
           DISPLAY "C2 " R
           COMPUTE D = FUNCTION MEDIAN (F M)
           DISPLAY "C3 " D
           DISPLAY "X1 " FUNCTION MEDIAN ((F + 0) M)
           COMPUTE R = FUNCTION MEDIAN ((F + 0) M)
           DISPLAY "X2 " R
           DISPLAY "X3 " FUNCTION MEDIAN ((F + 0) (G + 0))
           DISPLAY "E1 " FUNCTION MEDIAN (F M N)
           DISPLAY "S1 " FUNCTION MAX ((T) (F + 0))
           COMPUTE R = FUNCTION MAX ((T) (F + 0))
           DISPLAY "S2 " R
           DISPLAY "S3 " FUNCTION MIN ((F + 0) T)
           COMPUTE R = FUNCTION MIN ((F + 0) T)
           DISPLAY "S4 " R
           GOBACK.
       END PROGRAM PB4859MED.
      *>--- test
      *> id: pb4859_even_median_beside_a_binary64_argument_is_the_binary64_mean_below_2002
      *> rules: [RV-15.61.4-2]
      *> portable: unverified
      *>---
      *> kb/Work PB4859: the refused twin of pb4859_even_median_beside_a_binary64_argument_is_the_binary64_mean. USAGE FLOAT-LONG is a
      *> COBOL-2002 introduction, so below 2002 the data description is refused and no float item exists.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4859MDB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 F USAGE FLOAT-LONG VALUE 0.1.
       01 M PIC 9V9(20) VALUE 0.5.
       PROCEDURE DIVISION.
           DISPLAY "C1 " FUNCTION MEDIAN (F M)
           STOP RUN.
       END PROGRAM PB4859MDB.
      *>--- test
      *> id: pb4891_even_median_of_a_nested_selection_of_a_float_is_the_binary64_mean
      *> rules: [RV-15.61.4-2]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB4891: MAX, MIN and an odd MEDIAN return "the content of the argument" they select (ISO 15.59.4 1), 15.63.4 1),
      *> 15.61.4 1)), so a nested selection that selected a float item returns that binary64, and an even MEDIAN over it is the mean
      *> of the two middle values (15.61.4 2)) with a binary64 middle: the binary64 mean (docs/CONFORMANCE.md DOC-A.1-92b, as
      *> pb4859_even_median_beside_a_binary64_argument_is_the_binary64_mean). Which argument the nested call selects is a run-time
      *> fact; COMPUTE took the nested value's kind from the written operands of the outer call, saw no float item, and stored the
      *> exact mean of the float's expansion (0.30000000000000000277) where DISPLAY showed the binary64 mean 0.3.
      *> F = the double of 0.1 (0.1000000000000000055511...), M2 = 0.05, M = 0.5, N = 0.7, R PIC 9V9(20) (no ROUNDED: truncated).
      *> Values by Python floats:
      *>   A1  DISPLAY MEDIAN (MAX (F M2) M): MAX selects F, so (0.1 + 0.5) / 2 = 0.3
      *>   A2  COMPUTE R = the same: the double 0.3 is 0.2999999999999999888977697537..., so 0.29999999999999998889
      *>   B1  DISPLAY MEDIAN (MIN (F M) M): MIN selects F: 0.3;  B2  COMPUTE: 0.29999999999999998889
      *>   C1  DISPLAY MEDIAN (MEDIAN (F M2 N) M): the odd MEDIAN selects F: 0.3;  C2  COMPUTE: 0.29999999999999998889
      *>   D1  COMPUTE R = MEDIAN (MAX (F M) M): MAX selects M, both middles fixed-point: the exact mean 0.50000000000000000000
      *>   E1  DISPLAY MEDIAN (MEDIAN (F M) N): the inner even MEDIAN is the binary64 0.3, so (0.3 + 0.7) / 2 = 0.5
      *>   E2  COMPUTE: 0.50000000000000000000 (the exact mean of the inner double and 0.7 is 0.49999999999999999444)
      *>   N1  DISPLAY MEDIAN (- MAX (F M2) 1): the negation of the selected binary64 is a binary64, so (-0.1 + 1) / 2 = 0.45
      *>   N2  COMPUTE: the double 0.45 is 0.4500000000000000111022302462..., so 0.45000000000000001110
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4891MED.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 F USAGE FLOAT-LONG VALUE 0.1.
       01 M PIC 9V9(20) VALUE 0.5.
       01 M2 PIC 9V9(20) VALUE 0.05.
       01 N PIC 9V9(20) VALUE 0.7.
       01 R PIC 9V9(20).
       PROCEDURE DIVISION.
           DISPLAY "A1 " FUNCTION MEDIAN (FUNCTION MAX (F M2) M)
           COMPUTE R = FUNCTION MEDIAN (FUNCTION MAX (F M2) M)
           DISPLAY "A2 " R
           DISPLAY "B1 " FUNCTION MEDIAN (FUNCTION MIN (F M) M)
           COMPUTE R = FUNCTION MEDIAN (FUNCTION MIN (F M) M)
           DISPLAY "B2 " R
           DISPLAY "C1 " FUNCTION MEDIAN (FUNCTION MEDIAN (F M2 N) M)
           COMPUTE R = FUNCTION MEDIAN (FUNCTION MEDIAN (F M2 N) M)
           DISPLAY "C2 " R
           COMPUTE R = FUNCTION MEDIAN (FUNCTION MAX (F M) M)
           DISPLAY "D1 " R
           DISPLAY "E1 " FUNCTION MEDIAN (FUNCTION MEDIAN (F M) N)
           COMPUTE R = FUNCTION MEDIAN (FUNCTION MEDIAN (F M) N)
           DISPLAY "E2 " R
           DISPLAY "N1 " FUNCTION MEDIAN (- FUNCTION MAX (F M2) 1)
           COMPUTE R = FUNCTION MEDIAN (- FUNCTION MAX (F M2) 1)
           DISPLAY "N2 " R
           GOBACK.
       END PROGRAM PB4891MED.
      *>--- test
      *> id: pb4891_even_median_of_a_nested_selection_of_a_float_is_the_binary64_mean_below_2002
      *> rules: [RV-15.61.4-2]
      *> portable: unverified
      *>---
      *> kb/Work PB4891: the refused twin of pb4891_even_median_of_a_nested_selection_of_a_float_is_the_binary64_mean. USAGE
      *> FLOAT-LONG is a COBOL-2002 introduction, so below 2002 the data description is refused and no float item exists.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4891MDB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 F USAGE FLOAT-LONG VALUE 0.1.
       01 M PIC 9V9(20) VALUE 0.5.
       01 M2 PIC 9V9(20) VALUE 0.05.
       PROCEDURE DIVISION.
           DISPLAY "A1 " FUNCTION MEDIAN (FUNCTION MAX (F M2) M)
           STOP RUN.
       END PROGRAM PB4891MDB.
      *>--- test
      *> id: pb4924_even_median_mean_is_one_binary64_kind_on_display_and_compute
      *> rules: [RV-15.61.4-2]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB4924: the mean of an even MEDIAN with a binary64 middle is a binary64 (ISO 15.61.4 2), 15.4.1; docs/CONFORMANCE.md
      *> DOC-A.1-92b), a float item's content, and a MAX or MIN comparing it "according to the rules for simple conditions"
      *> (15.59.4 1), 15.63.4 1)) compares its exact value on DISPLAY as on COMPUTE. DISPLAY once ordered it by its shortest
      *> image, so a fixed value equal to that image tied with it and the leftmost won.
      *> F = the double of 0.1, M = 0.5, V = 0.30 (PIC 9V99), R PIC 9V9(20) (no ROUNDED: truncated).
      *> The mean of F and M as a double is 0.2999999999999999888977697537..., below V.
      *>   A1  DISPLAY MAX (MEDIAN (F M) V): V is greater, so V's own image 0.30 (the old image ordering tied and showed 0.3)
      *>   A2  COMPUTE R = the same: 0.30000000000000000000
      *>   B1  DISPLAY MIN (V MEDIAN (F M)): the mean is less, so its binary64 image 0.3 (the old tie showed V, 0.30)
      *>   B2  COMPUTE R = the same: 0.29999999999999998889
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4924MED.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 F USAGE FLOAT-LONG VALUE 0.1.
       01 M PIC 9V9(20) VALUE 0.5.
       01 V PIC 9V99 VALUE 0.30.
       01 R PIC 9V9(20).
       PROCEDURE DIVISION.
           DISPLAY "A1 " FUNCTION MAX (FUNCTION MEDIAN (F M) V)
           COMPUTE R = FUNCTION MAX (FUNCTION MEDIAN (F M) V)
           DISPLAY "A2 " R
           DISPLAY "B1 " FUNCTION MIN (V FUNCTION MEDIAN (F M))
           COMPUTE R = FUNCTION MIN (V FUNCTION MEDIAN (F M))
           DISPLAY "B2 " R
           GOBACK.
       END PROGRAM PB4924MED.
      *>--- test
      *> id: pb4924_even_median_mean_is_one_binary64_kind_on_display_and_compute_below_2002
      *> rules: [RV-15.61.4-2]
      *> portable: unverified
      *>---
      *> kb/Work PB4924: the refused twin of pb4924_even_median_mean_is_one_binary64_kind_on_display_and_compute. USAGE
      *> FLOAT-LONG is a COBOL-2002 introduction, so below 2002 the data description is refused and no float item exists.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4924MDB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 F USAGE FLOAT-LONG VALUE 0.1.
       01 M PIC 9V9(20) VALUE 0.5.
       01 V PIC 9V99 VALUE 0.30.
       PROCEDURE DIVISION.
           DISPLAY "A1 " FUNCTION MAX (FUNCTION MEDIAN (F M) V)
           STOP RUN.
       END PROGRAM PB4924MDB.
