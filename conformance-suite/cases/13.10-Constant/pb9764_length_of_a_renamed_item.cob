*>--- conformance-case
*> id: pb9764_length_of_a_renamed_item
*> rules: [GR-13.10.4-5, GR-13.10.4-6, 2014-GR-13.10.3-5, 2014-GR-13.10.3-6, 2002-GR-13.9.3-5, 2002-GR-13.9.3-6]
*> accept: {from: 2002}
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB9764 - §2023:13.10.4 GR5 and GR6 (§2014:13.10.3, §2002:13.9.3) give the constant the length its data-name has, and no rule
*> of §2023:13.10.3 excludes a level-66 item. §2023:13.18.45.4 GR1: without THROUGH, data-name-1 has all of the data attributes of data-name-2;
*> GR2: with it, the item is the group from data-name-2 through data-name-3. The items:
*>   G1 is 3 + 4 characters, the second an S9(3) with the group's SIGN LEADING SEPARATE; H redefines G1; P is X(5).
*>   RA RENAMES G1: 7.  RB RENAMES E1 THRU E2: 7.  RC RENAMES E2: 4 (the separate sign counts).
*>   RE RENAMES H2 THRU P: H2 is the last 2 of H's 7 characters, and P 5: 7.
*>   RT OF V, the RENAMES entry the type T brings to V: 2 + 1 = 3.
*>   C1 has 7 positions, of a constant that is written after it and before the record.
*>   In the record S the size of S2 is the length of RQ, which renames another member of S: 2.
*> Each length function beside a constant gives the same number (GR5 and GR6).
IDENTIFICATION DIVISION.
PROGRAM-ID. PB9764A.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 C1 PIC X(KB).
01 KB CONSTANT AS LENGTH OF RB OF R.
01 R.
   02 G1 SIGN IS LEADING SEPARATE.
      03 E1 PIC X(3).
      03 E2 PIC S9(3).
   02 H REDEFINES G1.
      03 H1 PIC X(5).
      03 H2 PIC X(2).
   02 P PIC X(5).
   66 RA RENAMES G1.
   66 RB RENAMES E1 THRU E2.
   66 RC RENAMES E2.
   66 RE RENAMES H2 THRU P.
01 KA CONSTANT AS LENGTH OF RA.
01 KC CONSTANT AS BYTE-LENGTH OF RC.
01 KD CONSTANT AS LENGTH OF RE.
01 T IS TYPEDEF.
   02 T1 PIC X(2).
   02 T2 PIC X(1).
   66 RT RENAMES T1 THRU T2.
01 V TYPE T.
01 KT CONSTANT AS LENGTH OF RT OF V.
01 S.
   02 S1 PIC X(2).
   02 S2 PIC X(KQ).
   66 RQ RENAMES S1.
01 KQ CONSTANT AS LENGTH OF RQ.
PROCEDURE DIVISION.
    DISPLAY KA " " KB " " KC " " KD " " KT " " KQ
    DISPLAY FUNCTION LENGTH(RA) " " FUNCTION LENGTH(RB) " " FUNCTION BYTE-LENGTH(RC) " " FUNCTION LENGTH(RE) " "
        FUNCTION LENGTH(RT OF V) " " FUNCTION LENGTH(S2)
    DISPLAY FUNCTION LENGTH(C1)
    STOP RUN.
