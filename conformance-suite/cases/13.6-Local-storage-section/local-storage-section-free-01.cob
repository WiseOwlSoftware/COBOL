*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: w67q_pb1132_ls_activation_reseed
*> rules: [GR-13.6.4-1, GR-13.6.4-2, GR-13.18.5.4-2, GR-14.6.2.3.2-L2.5]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB1132 - a program that is neither INITIAL nor RECURSIVE
      *> keeps ONE instance across CALLs, but its LOCAL-STORAGE is
      *> automatic data: §2023:8.6.4 "Their storage is allocated and set to
      *> initial state each time the runtime element containing them is
      *> activated", and §2023:14.6.2.3.2 action 5 "The address of each based
      *> item is set to null". So every CALL of W67QLSS sees LB NULL, and
      *> LA (whose ADDRESS OF is taken) back at its VALUE "INIT" - never
      *> the previous activation's address or "MUT!". The linkage-section
      *> based entry KB is not a formal: §2023:8.6.5 ends its association "at
      *> the end of the execution of the runtime element", so each CALL
      *> starts with no association (NULL). The WORKING-STORAGE based entry
      *> WB is STATIC data (§2023:8.6.4) and keeps its last-used address: NULL
      *> on the first CALL, held on the second.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W67QLSM.
       PROCEDURE DIVISION.
           CALL "W67QLSS"
           CALL "W67QLSS"
           GOBACK.
       END PROGRAM W67QLSM.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. W67QLSS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WB PIC X(4) BASED.
       01 WT PIC X(4) VALUE "WWWW".
       LOCAL-STORAGE SECTION.
       01 LB PIC X(4) BASED.
       01 LA PIC X(4) VALUE "INIT".
       01 LP USAGE POINTER.
       LINKAGE SECTION.
       01 KB PIC X(4) BASED.
       PROCEDURE DIVISION.
           IF ADDRESS OF LB = NULL
               DISPLAY "LB NULL"
           ELSE
               DISPLAY "LB HELD " LB
           END-IF
           IF ADDRESS OF KB = NULL
               DISPLAY "KB NULL"
           ELSE
               DISPLAY "KB HELD"
           END-IF
           IF ADDRESS OF WB = NULL
               DISPLAY "WB NULL"
           ELSE
               DISPLAY "WB HELD " WB
           END-IF
           DISPLAY "LA=" LA
           SET LP TO ADDRESS OF LA
           MOVE "MUT!" TO LA
           SET ADDRESS OF LB TO ADDRESS OF WT
           SET ADDRESS OF WB TO ADDRESS OF WT
           ALLOCATE KB
           GOBACK.
       END PROGRAM W67QLSS.
*>--- test
*> id: w67q-pb1132-ls-based-at-85
*> rules: [GR-13.6.4-1, GR-14.6.2.3.2-L2.5]
*> portable: unverified
*>---
      *> kb/Work PB1132 - the edition floor of the positive golden
      *> 2002/w67q_pb1132_ls_activation_reseed: a LOCAL-STORAGE SECTION
      *> (§2023:13.6, automatic data re-initialized on every activation,
      *> §2023:8.6.4) holding a BASED entry (§2023:13.18.5, whose implicit address
      *> §2023:14.6.2.3.2 action 5 sets to null) is COBOL-2002 source; the 85
      *> compiler refuses both the section and the clause (COBOL0900).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W67QN85S.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WT PIC X(4) VALUE "WWWW".
       LOCAL-STORAGE SECTION.
       01 LB PIC X(4) BASED.
       PROCEDURE DIVISION.
           SET ADDRESS OF LB TO ADDRESS OF WT
           GOBACK.
       END PROGRAM W67QN85S.
*>--- test
*> id: pb1215_method_local_storage_options_initialize
*> rules: [GR-13.6.4-2]
*> accept: [2023]
*> portable: unverified
*>---
      *> PB1215 - ISO 13.6.4 GR2 sends LOCAL-STORAGE to 11.9.10, whose
      *>   GR2 applies the OPTIONS INITIALIZE clause of the source element
      *>   to the storage allocated for the sections it names; 11.9.4 GR1
      *>   carries a class-level clause into the methods it contains
      *>   unless a method's own OPTIONS paragraph overrides it.
      *> cite.py --check 13.6.4 "Data items in the local-storage section
      *>   are initialized as indicated in 11.9.10" -> OK  13.6.4 2)
      *> Derivation (VALUE-less PIC X(3) LOCAL-STORAGE items):
      *>   LSICLS.M1 has its own INITIALIZE LOCAL-STORAGE TO X"41": every
      *>     activation starts AAA (invoked twice: AAA, AAA).
      *>   LSICLS.M2 has none and the class has none: no background, so the
      *>     alphanumeric item is spaces (no fill leaks between methods).
      *>   LSJCLS carries INITIALIZE LOCAL-STORAGE TO X"42" at class level:
      *>     its method M1 inherits it: BBB. Its method M3 has its own
      *>     clause TO X"43", which overrides: CCC.
       IDENTIFICATION DIVISION.
       CLASS-ID. LSICLS INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M1.
       OPTIONS.
           INITIALIZE LOCAL-STORAGE TO X"41".
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 F PIC X(3).
       PROCEDURE DIVISION.
           DISPLAY "F=[" F "]".
       END METHOD M1.
       METHOD-ID. M2.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 F PIC X(3).
       PROCEDURE DIVISION.
           DISPLAY "G=[" F "]".
       END METHOD M2.
       END OBJECT.
       END CLASS LSICLS.
       IDENTIFICATION DIVISION.
       CLASS-ID. LSJCLS INHERITS FROM BASE.
       OPTIONS.
           INITIALIZE LOCAL-STORAGE TO X"42".
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M1.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 F PIC X(3).
       PROCEDURE DIVISION.
           DISPLAY "J=[" F "]".
       END METHOD M1.
       METHOD-ID. M3.
       OPTIONS.
           INITIALIZE LOCAL-STORAGE TO X"43".
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 F PIC X(3).
       PROCEDURE DIVISION.
           DISPLAY "K=[" F "]".
       END METHOD M3.
       END OBJECT.
       END CLASS LSJCLS.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1215.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS LSICLS
           CLASS LSJCLS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O1 USAGE OBJECT REFERENCE LSICLS.
       01 O2 USAGE OBJECT REFERENCE LSJCLS.
       PROCEDURE DIVISION.
           INVOKE LSICLS "NEW" RETURNING O1
           INVOKE O1 "M1"
           INVOKE O1 "M1"
           INVOKE O1 "M2"
           INVOKE LSJCLS "NEW" RETURNING O2
           INVOKE O2 "M1"
           INVOKE O2 "M3"
           GOBACK.
END PROGRAM PB1215.
*>--- test
*> id: pb1251-factory-local-storage
*> rules: [SR-13.6.3-1]
*> portable: unverified
*>---
      *> kb/Work PB1251 - ISO §2023:13.6.3 SR1 (cite.py --check 13.6.3 "The local-storage section may be specified in a program defi" -> OK §2023:13.6.3 SR1):
      *> "The local-storage section may be specified in a program definition or function definition or in a method definition contained in a class definition."
      *> A factory definition is none of those, so a LOCAL-STORAGE SECTION written in the FACTORY
      *> paragraph's data division is a syntax-rule violation at EVERY edition with the OO facility.
      *> Before PB1251 it compiled clean and bound as persistent factory data. One table now judges it
      *> (OoDefinitionRules); the positive halves are the factory FILE / WORKING-STORAGE goldens
      *> (conformance:cases/_unassigned/oo_factory_file, oo_object_file).
       IDENTIFICATION DIVISION.
       CLASS-ID. PB1251FS INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       FACTORY.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 L1 PIC 9(3) VALUE 7.
       PROCEDURE DIVISION.
       METHOD-ID. M1.
       PROCEDURE DIVISION.
           DISPLAY "HI".
       END METHOD M1.
       END FACTORY.
       END CLASS PB1251FS.
*>--- test
*> id: pb1251-object-local-storage
*> rules: [SR-13.6.3-1]
*> portable: unverified
*>---
      *> kb/Work PB1251 - ISO §2023:13.6.3 SR1 (cite.py --check 13.6.3 "The local-storage section may be specified in a program defi" -> OK §2023:13.6.3 SR1):
      *> "The local-storage section may be specified in a program definition or function definition or in a method definition contained in a class definition."
      *> A instance definition is none of those, so a LOCAL-STORAGE SECTION written in the OBJECT
      *> paragraph's data division is a syntax-rule violation at EVERY edition with the OO facility.
      *> Before PB1251 it compiled clean and bound as persistent instance data. One table now judges it
      *> (OoDefinitionRules); the positive halves are the instance FILE / WORKING-STORAGE goldens
      *> (conformance:cases/_unassigned/oo_factory_file, oo_object_file).
       IDENTIFICATION DIVISION.
       CLASS-ID. PB1251OS INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 L1 PIC 9(3) VALUE 7.
       PROCEDURE DIVISION.
       METHOD-ID. M1.
       PROCEDURE DIVISION.
           DISPLAY "HI".
       END METHOD M1.
       END OBJECT.
       END CLASS PB1251OS.
