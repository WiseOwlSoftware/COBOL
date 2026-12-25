*>--- conformance-case
*> id: user_words_of_the_ethiopic_row
*> rules: [2014-GR-B.3.1-T1.42]
*> accept: [2014]
*> requires: [A.4.6]
*> source-format: free
*>---
*> §2014:B.3.1 Table 1, the row of Ethiopic (1200-1206 to 1348-135A, 317
*> characters): every character of the row stands in a user-defined word of
*> this program. A compiler that leaves one of the characters out refuses the
*> word that holds it.
IDENTIFICATION DIVISION.
PROGRAM-ID. B31ETH.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 ሀሁሂሃሄህሆለሉሊላሌልሎሏሐሑሒሓሔሕሖሗመሙሚማ-01 PIC X(4) VALUE "E-01".
01 ሜምሞሟሠሡሢሣሤሥሦሧረሩሪራሬርሮሯሰሱሲሳሴስሶ-02 PIC X(4) VALUE "E-02".
01 ሷሸሹሺሻሼሽሾሿቀቁቂቃቄቅቆቈቊቋቌቍቐቑቒቓቔቕ-03 PIC X(4) VALUE "E-03".
01 ቖቘቚቛቜቝበቡቢባቤብቦቧቨቩቪቫቬቭቮቯተቱቲታቴ-04 PIC X(4) VALUE "E-04".
01 ትቶቷቸቹቺቻቼችቾቿኀኁኂኃኄኅኆኈኊኋኌኍነኑኒና-05 PIC X(4) VALUE "E-05".
01 ኔንኖኗኘኙኚኛኜኝኞኟአኡኢኣኤእኦኧከኩኪካኬክኮ-06 PIC X(4) VALUE "E-06".
01 ኰኲኳኴኵኸኹኺኻኼኽኾዀዂዃዄዅወዉዊዋዌውዎዐዑዒ-07 PIC X(4) VALUE "E-07".
01 ዓዔዕዖዘዙዚዛዜዝዞዟዠዡዢዣዤዥዦዧየዩዪያዬይዮ-08 PIC X(4) VALUE "E-08".
01 ደዱዲዳዴድዶዷዸዹዺዻዼዽዾዿጀጁጂጃጄጅጆጇገጉጊ-09 PIC X(4) VALUE "E-09".
01 ጋጌግጎጐጒጓጔጕጘጙጚጛጜጝጞጠጡጢጣጤጥጦጧጨጩጪ-10 PIC X(4) VALUE "E-10".
01 ጫጬጭጮጯጰጱጲጳጴጵጶጷጸጹጺጻጼጽጾጿፀፁፂፃፄፅ-11 PIC X(4) VALUE "E-11".
01 ፆፈፉፊፋፌፍፎፏፐፑፒፓፔፕፖፗፘፙፚ-12 PIC X(4) VALUE "E-12".
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY ሀሁሂሃሄህሆለሉሊላሌልሎሏሐሑሒሓሔሕሖሗመሙሚማ-01
    DISPLAY ሜምሞሟሠሡሢሣሤሥሦሧረሩሪራሬርሮሯሰሱሲሳሴስሶ-02
    DISPLAY ሷሸሹሺሻሼሽሾሿቀቁቂቃቄቅቆቈቊቋቌቍቐቑቒቓቔቕ-03
    DISPLAY ቖቘቚቛቜቝበቡቢባቤብቦቧቨቩቪቫቬቭቮቯተቱቲታቴ-04
    DISPLAY ትቶቷቸቹቺቻቼችቾቿኀኁኂኃኄኅኆኈኊኋኌኍነኑኒና-05
    DISPLAY ኔንኖኗኘኙኚኛኜኝኞኟአኡኢኣኤእኦኧከኩኪካኬክኮ-06
    DISPLAY ኰኲኳኴኵኸኹኺኻኼኽኾዀዂዃዄዅወዉዊዋዌውዎዐዑዒ-07
    DISPLAY ዓዔዕዖዘዙዚዛዜዝዞዟዠዡዢዣዤዥዦዧየዩዪያዬይዮ-08
    DISPLAY ደዱዲዳዴድዶዷዸዹዺዻዼዽዾዿጀጁጂጃጄጅጆጇገጉጊ-09
    DISPLAY ጋጌግጎጐጒጓጔጕጘጙጚጛጜጝጞጠጡጢጣጤጥጦጧጨጩጪ-10
    DISPLAY ጫጬጭጮጯጰጱጲጳጴጵጶጷጸጹጺጻጼጽጾጿፀፁፂፃፄፅ-11
    DISPLAY ፆፈፉፊፋፌፍፎፏፐፑፒፓፔፕፖፗፘፙፚ-12
    STOP RUN.
