*>--- conformance-case
*> id: returning_item_interface_between_two_methods_of_a_class
*> rules: [GR-9.3.6-L4.2, 2014-GR-9.3.6-L4.2]
*> accept: {from: 2014}
*> requires: [A.3-45, A.4.10]
*> source-format: free
*>---
*> §2023:9.3.6 and §2014:9.3.6, the criteria of an exact match, 2) b): "If the parameter or returning item in the invoked
*> method is described with an interface-name, the corresponding parameter or returning item in is described with the same
*> interface- name." Of two methods of a class that match, preference is given "second to those methods where the
*> returning item is an exact match, and then to the first method defined".
*> P7D2RD has two methods M without parameters: the first returns a reference of the interface P7D2RI2, which inherits
*> P7D2RI1, and the second a reference of P7D2RI1. V1, a reference of P7D2RI1, could be set from either, and only the
*> second is an exact match, so SAME INTERFACE. V2, a reference of P7D2RI2, is an exact match of the first (it could not
*> be set from the second): INHERITING INTERFACE.
*> Two methods of one name in a class are parametric polymorphism, which is optional (§2023:A.4.10 item 3, §2014:A.4.9
*> item 3), and the algorithm of the resolution is processor-dependent (§2023:A.3 item 45, §2014:A.3 item 39).
*> A compiler that asks for the interface-name of parameters only takes both as exact for V1 and prints INHERITING
*> INTERFACE twice.
IDENTIFICATION DIVISION.
INTERFACE-ID. P7D2RI1.
PROCEDURE DIVISION.
END INTERFACE P7D2RI1.
IDENTIFICATION DIVISION.
INTERFACE-ID. P7D2RI2 INHERITS FROM P7D2RI1.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    INTERFACE P7D2RI1.
PROCEDURE DIVISION.
END INTERFACE P7D2RI2.
IDENTIFICATION DIVISION.
CLASS-ID. P7D2RD INHERITS FROM BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS BASE
    INTERFACE P7D2RI1
    INTERFACE P7D2RI2.
IDENTIFICATION DIVISION.
OBJECT.
PROCEDURE DIVISION.
METHOD-ID. M.
DATA DIVISION.
LINKAGE SECTION.
01 R USAGE OBJECT REFERENCE P7D2RI2.
PROCEDURE DIVISION RETURNING R.
    DISPLAY "INHERITING INTERFACE"
    SET R TO NULL.
END METHOD M.
METHOD-ID. M.
DATA DIVISION.
LINKAGE SECTION.
01 R USAGE OBJECT REFERENCE P7D2RI1.
PROCEDURE DIVISION RETURNING R.
    DISPLAY "SAME INTERFACE"
    SET R TO NULL.
END METHOD M.
END OBJECT.
END CLASS P7D2RD.
IDENTIFICATION DIVISION.
PROGRAM-ID. P7D2RP.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS P7D2RD
    INTERFACE P7D2RI1
    INTERFACE P7D2RI2.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 O USAGE OBJECT REFERENCE P7D2RD.
01 V1 USAGE OBJECT REFERENCE P7D2RI1.
01 V2 USAGE OBJECT REFERENCE P7D2RI2.
PROCEDURE DIVISION.
MAIN-PARA.
    INVOKE P7D2RD "NEW" RETURNING O
    INVOKE O "M" RETURNING V1
    INVOKE O "M" RETURNING V2
    STOP RUN.
END PROGRAM P7D2RP.
