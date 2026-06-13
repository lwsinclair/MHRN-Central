/* ---------------------------------------------------------------------
   MHRN-Central — UpdateMHRx_NDC_send2.sas (adapted to run standalone).

   Logic is unchanged from the source: filter the unified NDC table for
   mental-health medications by generic/brand name, restrict to oral
   formulations, drop the new NDCs against a prior-year list, and
   summarize with PROC FREQ. The only adaptations are:
     - vdw.unifiedndc      -> vdw_unifiedndc (mock table built in autoexec)
     - out.*  / worklib.*  -> WORK / worklib (work) library
     - &oldNDCfile          -> worklib.mhrn_ndc2011 (mock prior-year list)
   The IN: name lists, PROC SQL dedup, scan()-derived active ingredient,
   and PROC FREQ tables are exactly as the author wrote them.
--------------------------------------------------------------------- */

%let oldNDCfile =worklib.mhrn_ndc2011;
%let newNDCfile =worklib.mhrn_ndc2012;

proc contents data=vdw_unifiedndc;
run;

data genericsearch;
	set vdw_unifiedndc;
	if upcase(generic) IN:('AMITRIPTYLINE', 'AMOXAPINE', 'BUPROPION','CITALOPRAM', 'CHLORDIAZEPOXIDE/A', 'CLOMIPRAMINE',
		'DESIPRAMINE','DESVENLAFAXINE', 'DOXEPIN','DULOXETINE','ESCITALOPRAM','FLUOXETINE','FLUVOXAMINE',
		'IMIPRAMINE', 'ISOCARBOXAZID','MAPROTILINE', 'MIRTAZAPINE','NEFAZODONE','NORTRIPTYLINE', 'NOMIFENSINE',
		'PAROXETINE', 'PERPHENAZINE', 'PHENELZINE','PROTRIPTYLINE', 'SELEGILINE', 'SERTRALINE', 'TRANYLCYPROMINE',
		'TRAZODONE', 'TRIMIPRAMINE', 'VENLAFAXINE', 'VILAZODONE')
	or upcase(brand)  IN:('AMITRIPTYLINE', 'AMOXAPINE', 'BUPROPION','CITALOPRAM', 'CHLORDIAZEPOXIDE/A', 'CLOMIPRAMINE',
		'DESIPRAMINE','DESVENLAFAXINE', 'DOXEPIN','DULOXETINE','ESCITALOPRAM','FLUOXETINE','FLUVOXAMINE',
		'IMIPRAMINE', 'ISOCARBOXAZID','MAPROTILINE', 'MIRTAZAPINE','NEFAZODONE','NORTRIPTYLINE', 'NOMIFENSINE',
		'PAROXETINE', 'PERPHENAZINE', 'PHENELZINE','PROTRIPTYLINE','SELEGILINE', 'SERTRALINE', 'TRANYLCYPROMINE',
		'TRAZODONE', 'TRIMIPRAMINE', 'VENLAFAXINE', 'VIIBRYD')
	or upcase(generic) IN:('ALPRAZOLAM', 'AMPHET', 'D-AMPHET', 'DEXTROAMPHET', 'METHAMPHET', 'ARIPIPRAZOLE',
		'ARMODAFINIL','ASENAPINE','ATOMOXETINE', 'BUSPIRONE', 'CARBAMAZEPINE', 'CHLORDIAZEPOXIDE',
		'CHLORPROMAZINE','CHLORPROTHIXENE', 'CLONAZEPAM', 'CLONIDINE', 'CLORAZEPATE','CLOZAPINE',
		'DEXMETHYLPHENIDATE', 'DEXTROAMPHETAMINE', 'DIAZEPAM', 'DIVALPROEX', 'ESTAZOLAM', 'ESZOPICLONE',
		 'ETHCHLORVYNOL', 'FLUPHENAZINE', 'FLURAZEPAM', 'GABAPENTIN', 'GUANFACINE', 'HALAZEPAM',
		 'HALOPERIDOL', 'HYDROXYZINE', 'ILOPERIDONE', 'LAMOTRIGINE', 'LISDEXAMFETAMINE', 'LITHIUM',
		'LORAZEPAM', 'LOXAPINE', 'MEPROBAMATE', 'MESORIDAZINE', 'METHYLPHENIDATE', 'MODAFINIL', 'MOLINDONE',
		'OLANZAPINE', 'OXAZEPAM', 'OXCARBAZEPINE', 'PALIPERIDONE', 'PERPHENAZINE', 'PIMOZIDE',
		'PRAZEPAM', 'PREGABALINE', 'PROCHLORPERAZINE', 'PROMAZINE', 'QUAZEPAM', 'QUETIAPINE', 'RAMELTEON',
		'RISPERIDONE','TEMAZEPAM', 'THIORIDAZINE', 'THIOTHIXENE', 'TIAGABINE', 'TOPIRAMATE', 'TRIAZOLAM',
		'TRIFLUOPERAZINE', 'VALPRO', 'ZALEPLON', 'ZIPRASIDONE', 'ZOLPIDEM', 'ZONISAMIDE')
	or upcase(brand) IN:('ALPRAZOLAM', 'AMPHET', 'D-AMPHET', 'DEXTROAMPHET', 'METHAMPHET', 'ARIPIPRAZOLE',
		'ARMODAFINIL','ASENAPINE', 'ATOMOXETINE', 'BUSPIRONE', 'CARBAMAZEPINE', 'CHLORDIAZEPOXIDE',
		'CHLORPROMAZINE', 'CHLORPROTHIXENE', 'CLONAZEPAM', 'CLONIDINE', 'CLORAZEPATE','CLOZAPINE',
		'DEXMETHYLPHENIDATE', 'DEXTROAMPHETAMINE', 'DIAZEPAM', 'DIVALPROEX', 'ESTAZOLAM', 'ESZOPICLONE',
		 'ETHCHLORVYNOL', 'FLUPHENAZINE', 'FLURAZEPAM', 'GABAPENTIN', 'GUANFACINE', 'HALAZEPAM',
		 'HALOPERIDOL', 'HYDROXYZINE', 'ILOPERIDONE', 'LAMOTRIGINE', 'LISDEXAMFETAMINE', 'LITHIUM',
		'LORAZEPAM', 'LOXAPINE', 'MEPROBAMATE', 'MESORIDAZINE', 'METHYLPHENIDATE', 'MODAFINIL', 'MOLINDONE',
		'OLANZAPINE', 'OXAZEPAM', 'OXCARBAZEPINE', 'PALIPERIDONE', 'PERPHENAZINE', 'PIMOZIDE',
		'PRAZEPAM', 'PREGABALINE', 'PROCHLORPERAZINE', 'PROMAZINE', 'QUAZEPAM', 'QUETIAPINE', 'RAMELTEON',
		'RISPERIDONE','TEMAZEPAM', 'THIORIDAZINE', 'THIOTHIXENE', 'TIAGABINE', 'TOPIRAMATE', 'TRIAZOLAM',
		'TRIFLUOPERAZINE', 'VALPRO', 'ZALEPLON', 'ZIPRASIDONE', 'ZOLPIDEM', 'ZONISAMIDE')
	;
run;
data brandsearch;
	set vdw_unifiedndc;
	if lowcase(generic) IN: ('amitril', 'anafranil', 'aplenzin', 'appbutamone', 'asendin', 'aventyl',
		'budeprion', 'buproban', 'celexa', 'cymbalta', 'desyrel', 'duo-vil',
		'effexor', 'elavil', 'eldepryl', 'endep', 'etrafon', 'forfivo', 'gaboxetine', 'janimine',
		'lexapro', 'limbitrol', 'ludiomil', 'luvox', 'marplan', 'merital', 'nardil', 'norpramin',
		'oleptro', 'pamelor', 'paxil', 'pertofrane', 'pexeva', 'pristiq', 'prozac', 'remeron', 'rapiflux',
		'sarafem', 'selfemra', 'sentroxatine', 'serzone', 'sinequan', 'surmontil', 'symbyax', 'silenor',
		'tofranil', 'trazamine', 'trialodine', 'triavil', 'viibryd', 'vivactil', 'wellbutrin', 'zoloft', 'zyban')
	OR lowcase(brand) IN: ('amitril', 'anafranil', 'aplenzin', 'appbutamone', 'asendin', 'aventyl',
		'budeprion', 'buproban', 'celexa', 'cymbalta', 'desyrel', 'duo-vil',
		'effexor', 'elavil', 'eldepryl', 'endep', 'etrafon', 'forfivo', 'gaboxetine', 'janimine',
		'lexapro', 'limbitrol', 'ludiomil', 'luvox', 'marplan', 'merital', 'nardil', 'norpramin',
		'oleptro', 'pamelor', 'paxil', 'pertofrane', 'pexeva', 'pristiq', 'prozac', 'remeron', 'rapiflux',
		'sarafem', 'selfemra', 'sentroxatine', 'serzone', 'sinequan', 'surmontil', 'symbyax', 'silenor',
		'tofranil', 'trazamine', 'trialodine', 'triavil', 'viibryd', 'vivactil', 'wellbutrin', 'zoloft', 'zyban')
	OR  lowcase(generic) IN:('ritalin', 'concerta', 'methylin', 'metadate', 'dexedrine', 'dextrostat','focalin', 'adderall', 'vyvanase',
		'ativan', 'cdp', 'ceberclon', 'centrax', 'clonopin',  'dalmane',
		'dizac', 'doral', 'gabazolamine', 'halcion', 'klonopin', 'libritabs', 'librium', 'lipoxide',
		'mitran', 'niravam', 'poxi', 'paxipam', 'restoril', 'serax', 'strazepam', 'tranxene',
		 'valium', 'valrelease', 'xanax')
	OR  lowcase(BRAND) IN:('ritalin', 'concerta', 'methylin', 'metadate', 'dexedrine', 'dextrostat','focalin', 'adderall', 'vyvanase',
		'ativan', 'cdp', 'ceberclon', 'centrax', 'clonopin',  'dalmane',
		'dizac', 'doral', 'gabazolamine', 'halcion', 'klonopin', 'libritabs', 'librium', 'lipoxide',
		'mitran', 'niravam', 'poxi', 'paxipam', 'restoril', 'serax', 'strazepam', 'tranxene',
	    'valium', 'valrelease', 'xanax')
	or  lowcase(generic) IN: ('strattera', 'provigil', 'catapres', 'tenex', 'nuvigil',
		'lithobid', 'eskalith', 'lithonate', 'lithotabs',
		'depakote', 'tegretol', 'carbatrol', 'lamictal', 'trileptal', 'neurontin', 'topamax', 'gabatril', 'zonegran',
		'abilify', 'saphris', 'clozaril', 'fanapt', 'zyprexa', 'invega', 'seroquel', 'risperdal', 'geodon',
		'thorazine', 'taracten', 'fluanxol', 'prolixin', 'haldol', 'loxitane', 'serentil', 'moban', 'navane',
		'trilafon', 'orap', 'compazine', 'sparine', 'mellaril', 'navane', 'stelazine',
		'ambien', 'lunesta', 'sonata', 'rozerem', 'buspar', 'atarax', 'miltown', 'equanil', 'lyrica')
	or  lowcase(BRAND) IN: ('strattera', 'provigil', 'catapres', 'tenex', 'nuvigil',
		'lithobid', 'eskalith', 'lithonate', 'lithotabs',
		'depakote', 'tegretol', 'carbatrol', 'lamictal', 'trileptal', 'neurontin', 'topamax', 'gabatril', 'zonegran',
		'abilify', 'saphris', 'clozaril', 'fanapt', 'zyprexa', 'invega', 'seroquel', 'risperdal', 'geodon',
		'thorazine', 'taracten', 'fluanxol', 'prolixin', 'haldol', 'loxitane', 'serentil', 'moban', 'navane',
		'trilafon', 'orap', 'compazine', 'sparine', 'mellaril', 'navane', 'stelazine',
		'ambien', 'lunesta', 'sonata', 'rozerem', 'buspar', 'atarax', 'miltown', 'equanil', 'lyrica')
;
run;
data allMHdrugs;
	set genericsearch brandsearch;
	if fdb_route ne 'ORAL' then delete;
	if rxn_dose_form in: ('Injectable', 'Prefilled', 'Rectal', 'Topical', 'Transdermal') then delete;
	if generic in: ('HOMEOPATHIC') THEN DELETE;
run;
proc contents data=allMHdrugs;
run;

proc sql;
	create table newndc as
	select *
	from allMHdrugs
	where ndc not in (select ndc from &oldndcfile)
	;
quit;
proc freq data=newndc;
	tables generic rxn_dose_form fdb_route;
run;

data newndc_clean;
	set newndc;
	length active_ingred $25.;
	active_ingred = scan(Generic,1,' ');
/*	 if generic in:('THEOPHYLLINE') then delete; */
	/*asthma drug incombo with anti-anxiety;*/
run;
proc freq data=newndc_clean;
	tables active_ingred;
run;
