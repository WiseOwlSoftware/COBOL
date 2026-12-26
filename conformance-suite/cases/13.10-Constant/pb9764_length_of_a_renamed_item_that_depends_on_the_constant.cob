*>--- conformance-case
*> id: pb9764_length_of_a_renamed_item_that_depends_on_the_constant
*> rules: [SR-13.10.3-4, 2014-SR-13.10.2-4, 2002-SR-13.9.2-4]
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB9764 - §2023:13.10.3 SR4 (§2014:13.10.2 SR4, §2002:13.9.2 SR4): "The length of data-name-1 or data-name-2 shall not be
*> dependent, directly or indirectly, upon the value of constant-name-1." RN renames E1 THRU E2, and the size of E2 is the constant K, whose
*> value is the length of RN.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB9764B.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 R.
   02 E1 PIC X(3).
   02 E2 PIC X(K).
   66 RN RENAMES E1 THRU E2.
01 K CONSTANT AS LENGTH OF RN.
PROCEDURE DIVISION.
    STOP RUN.
