options obs=100;

/* ---------------------------------------------------------------------
   Bundle setup for UpdateMHRx_NDC_send2.sas (MHRN-Central).

   The upstream script reads vdw.unifiedndc from a site-specific VDW
   LIBNAME and a prior-year NDC list. For a self-contained run we stand
   up a small unifiedndc with the documented column shape (generic,
   brand, ndc, fdb_route, rxn_dose_form) and a small prior-year list.

   Column shape follows the data dictionary in the source file:
     ndc              National Drug Code (5-4-2, no dashes)
     generic          Preferred Generic Name
     brand            FDB Brand Name / EDW Trade Name
     fdb_route        FDB route of administration
     rxn_dose_form    RxNorm dose form
   Rows are chosen to exercise each filter branch the script uses.
--------------------------------------------------------------------- */

data vdw_unifiedndc;
  length ndc $13 generic $105 brand $105 fdb_route $20 rxn_dose_form $30;
  infile datalines dsd dlm='|' truncover;
  input ndc $ generic $ brand $ fdb_route $ rxn_dose_form $;
datalines;
00093005601|FLUOXETINE|PROZAC|ORAL|Oral Capsule
00093109101|SERTRALINE|ZOLOFT|ORAL|Oral Tablet
00115570201|BUPROPION|WELLBUTRIN|ORAL|Extended Release Oral Tablet
00006072131|ESCITALOPRAM|LEXAPRO|ORAL|Oral Tablet
50458051030|PAROXETINE|PAXIL|ORAL|Oral Tablet
00002323130|DULOXETINE|CYMBALTA|ORAL|Delayed Release Oral Capsule
00378181201|CITALOPRAM|CELEXA|ORAL|Oral Tablet
00069421030|VENLAFAXINE|EFFEXOR|ORAL|Extended Release Oral Capsule
00056017070|MIRTAZAPINE|REMERON|ORAL|Oral Tablet
60505255001|DIAZEPAM|VALIUM|ORAL|Oral Tablet
00140000401|ALPRAZOLAM|XANAX|ORAL|Oral Tablet
00781108101|LORAZEPAM|ATIVAN|ORAL|Oral Tablet
00078043215|CLONAZEPAM|KLONOPIN|ORAL|Oral Tablet
00069153041|QUETIAPINE|SEROQUEL|ORAL|Oral Tablet
00002441460|OLANZAPINE|ZYPREXA|ORAL|Oral Tablet
50458030001|RISPERIDONE|RISPERDAL|ORAL|Oral Tablet
00074336213|ARIPIPRAZOLE|ABILIFY|ORAL|Oral Tablet
00904629361|METHYLPHENIDATE|RITALIN|ORAL|Extended Release Oral Tablet
54092051301|LISDEXAMFETAMINE|VYVANSE|ORAL|Oral Capsule
00078035905|LITHIUM|LITHOBID|ORAL|Extended Release Oral Tablet
00074311113|DIVALPROEX|DEPAKOTE|ORAL|Delayed Release Oral Tablet
00078050905|LAMOTRIGINE|LAMICTAL|ORAL|Oral Tablet
00071041924|GABAPENTIN|NEURONTIN|ORAL|Oral Capsule
00074311213|TOPIRAMATE|TOPAMAX|ORAL|Oral Tablet
00024559010|ZOLPIDEM|AMBIEN|ORAL|Oral Tablet
00310075090|ESZOPICLONE|LUNESTA|ORAL|Oral Tablet
00087672041|BUSPIRONE|BUSPAR|ORAL|Oral Tablet
00574710030|ATOMOXETINE|STRATTERA|ORAL|Oral Capsule
00074179001|RISPERIDONE|RISPERDAL CONSTA|INTRAMUSCULAR|Injectable Suspension
00002772801|OLANZAPINE|ZYPREXA RELPREVV|INTRAMUSCULAR|Prefilled Syringe
12345678901|LIDOCAINE|LIDODERM|TOPICAL|Topical Patch
98765432101|ACETAMINOPHEN|TYLENOL|ORAL|Oral Tablet
11111222233|IBUPROFEN|ADVIL|ORAL|Oral Tablet
22222333344|ARNICA MONTANA HOMEOPATHIC|HYLANDS|ORAL|Oral Tablet
33333444455|FENTANYL|DURAGESIC|TRANSDERMAL|Transdermal System
;
run;

/* Prior-year NDC list for the PROC SQL "not in" dedup. A handful of the
   NDCs above are treated as already known so newndc is genuinely a
   difference, not a copy. The upstream macro refers to it as
   worklib.mhrn_ndc2011, so we keep a worklib library here. */
libname worklib '.';

data worklib.mhrn_ndc2011;
  length ndc $13;
  infile datalines truncover;
  input ndc $;
datalines;
00093005601
00093109101
00115570201
;
run;
