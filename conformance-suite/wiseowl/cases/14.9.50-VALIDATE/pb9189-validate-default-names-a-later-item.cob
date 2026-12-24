*>--- conformance-case
*> id: pb9189-validate-default-names-a-later-item
*> rules: [GR-14.9.50.4-10, 2014-GR-14.9.46.3-10, 2002-GR-14.8.46.3-10]
*> source-format: free
*> portable: unverified
*>---
*> §2023:14.9.50.4 GR10 (§2014:14.9.46.3 GR10, §2002:14.8.46.3 GR10): identifier-1 "shall not contain or overlap any data item
*> specified in a DEFAULT clause contained in or subordinate to the description of identifier-1 unless that DEFAULT clause
*> follows ... the description of the data item that the DEFAULT clause references". The clause of A names B, which follows
*> A in REC. The entry of A has no DESTINATION, VALID or INVALID clause, and the rule does not ask for one.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB9189A.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 REC.
   05 A PIC X DEFAULT B.
   05 B PIC X.
PROCEDURE DIVISION.
MAIN.
    VALIDATE REC
    STOP RUN.
