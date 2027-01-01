(()=>{var Gu=Object.defineProperty;var Q0=(e,t,r)=>t in e?Gu(e,t,{enumerable:!0,configurable:!0,writable:!0,value:r}):e[t]=r;var Ot=(e=>typeof require<"u"?require:typeof Proxy<"u"?new Proxy(e,{get:(t,r)=>(typeof require<"u"?require:t)[r]}):e)(function(e){if(typeof require<"u")return require.apply(this,arguments);throw Error('Dynamic require of "'+e+'" is not supported')});var Vu=(e,t,r)=>()=>{if(r)throw r[0];try{return e&&(t=e(e=0)),t}catch(a){throw r=[a],a}};var Hu=(e,t)=>{for(var r in t)Gu(e,r,{get:t[r],enumerable:!0})};var ju=(e,t,r)=>Q0(e,typeof t!="symbol"?t+"":t,r);var Ku={};Hu(Ku,{createPiperPhonemize:()=>J0});var J0,Zu=Vu(()=>{J0=(()=>{var e=typeof document<"u"&&document.currentScript?document.currentScript.src:void 0;return typeof __filename<"u"&&(e=e||__filename),function(t={}){var r=t,a,n;r.ready=new Promise((l,f)=>{a=l,n=f}),r.expectedDataFileDownloads||(r.expectedDataFileDownloads=0),r.expectedDataFileDownloads++,(function(){if(!(r.ENVIRONMENT_IS_PTHREAD||r.$ww)){var l=function(f){typeof window=="object"?window.encodeURIComponent(window.location.pathname.toString().substring(0,window.location.pathname.toString().lastIndexOf("/"))+"/"):typeof process>"u"&&typeof location<"u"&&encodeURIComponent(location.pathname.toString().substring(0,location.pathname.toString().lastIndexOf("/"))+"/");var w="piper_phonemize.data",x="piper_phonemize.data";typeof r.locateFilePackage=="function"&&!r.locateFile&&(r.locateFile=r.locateFilePackage,C("warning: you defined Module.locateFilePackage, that has been renamed to Module.locateFile (using your locateFilePackage for now)"));var A=r.locateFile?r.locateFile(x,""):x,B=f.remote_package_size;function U(we,fe,pe,$e){if(typeof process=="object"&&typeof process.versions=="object"&&typeof process.versions.node=="string"){Ot("fs").readFile(we,function(ze,Be){ze?$e(ze):pe(Be.buffer)});return}var Oe=new XMLHttpRequest;Oe.open("GET",we,!0),Oe.responseType="arraybuffer",Oe.onprogress=function(ze){var Be=we,V=fe;if(ze.total&&(V=ze.total),ze.loaded){Oe.addedTotal?r.dataFileDownloads[Be].loaded=ze.loaded:(Oe.addedTotal=!0,r.dataFileDownloads||(r.dataFileDownloads={}),r.dataFileDownloads[Be]={loaded:ze.loaded,total:V});var le=0,at=0,Ve=0;for(var lt in r.dataFileDownloads){var Je=r.dataFileDownloads[lt];le+=Je.total,at+=Je.loaded,Ve++}le=Math.ceil(le*r.expectedDataFileDownloads/Ve),r.setStatus&&r.setStatus(`Downloading data... (${at}/${le})`)}else r.dataFileDownloads||r.setStatus&&r.setStatus("Downloading data...")},Oe.onerror=function(ze){throw new Error("NetworkError for: "+we)},Oe.onload=function(ze){if(Oe.status==200||Oe.status==304||Oe.status==206||Oe.status==0&&Oe.response){var Be=Oe.response;pe(Be)}else throw new Error(Oe.statusText+" : "+Oe.responseURL)},Oe.send(null)}function F(we){console.error("package error:",we)}var te=null,ye=r.getPreloadedPackage?r.getPreloadedPackage(A,B):null;ye||U(A,B,function(we){te?(te(we),te=null):ye=we},F);function Ie(){function we(ze,Be){if(!ze)throw Be+new Error().stack}r.FS_createPath("/","espeak-ng-data",!0,!0),r.FS_createPath("/espeak-ng-data","lang",!0,!0),r.FS_createPath("/espeak-ng-data/lang","aav",!0,!0),r.FS_createPath("/espeak-ng-data/lang","art",!0,!0),r.FS_createPath("/espeak-ng-data/lang","azc",!0,!0),r.FS_createPath("/espeak-ng-data/lang","bat",!0,!0),r.FS_createPath("/espeak-ng-data/lang","bnt",!0,!0),r.FS_createPath("/espeak-ng-data/lang","ccs",!0,!0),r.FS_createPath("/espeak-ng-data/lang","cel",!0,!0),r.FS_createPath("/espeak-ng-data/lang","cus",!0,!0),r.FS_createPath("/espeak-ng-data/lang","dra",!0,!0),r.FS_createPath("/espeak-ng-data/lang","esx",!0,!0),r.FS_createPath("/espeak-ng-data/lang","gmq",!0,!0),r.FS_createPath("/espeak-ng-data/lang","gmw",!0,!0),r.FS_createPath("/espeak-ng-data/lang","grk",!0,!0),r.FS_createPath("/espeak-ng-data/lang","inc",!0,!0),r.FS_createPath("/espeak-ng-data/lang","ine",!0,!0),r.FS_createPath("/espeak-ng-data/lang","ira",!0,!0),r.FS_createPath("/espeak-ng-data/lang","iro",!0,!0),r.FS_createPath("/espeak-ng-data/lang","itc",!0,!0),r.FS_createPath("/espeak-ng-data/lang","jpx",!0,!0),r.FS_createPath("/espeak-ng-data/lang","map",!0,!0),r.FS_createPath("/espeak-ng-data/lang","miz",!0,!0),r.FS_createPath("/espeak-ng-data/lang","myn",!0,!0),r.FS_createPath("/espeak-ng-data/lang","poz",!0,!0),r.FS_createPath("/espeak-ng-data/lang","roa",!0,!0),r.FS_createPath("/espeak-ng-data/lang","sai",!0,!0),r.FS_createPath("/espeak-ng-data/lang","sem",!0,!0),r.FS_createPath("/espeak-ng-data/lang","sit",!0,!0),r.FS_createPath("/espeak-ng-data/lang","tai",!0,!0),r.FS_createPath("/espeak-ng-data/lang","trk",!0,!0),r.FS_createPath("/espeak-ng-data/lang","urj",!0,!0),r.FS_createPath("/espeak-ng-data/lang","zle",!0,!0),r.FS_createPath("/espeak-ng-data/lang","zls",!0,!0),r.FS_createPath("/espeak-ng-data/lang","zlw",!0,!0),r.FS_createPath("/espeak-ng-data","mbrola_ph",!0,!0),r.FS_createPath("/espeak-ng-data","voices",!0,!0),r.FS_createPath("/espeak-ng-data/voices","!v",!0,!0),r.FS_createPath("/espeak-ng-data/voices","mb",!0,!0);function fe(ze,Be,V){this.start=ze,this.end=Be,this.audio=V}fe.prototype={requests:{},open:function(ze,Be){this.name=Be,this.requests[Be]=this,r.addRunDependency(`fp ${this.name}`)},send:function(){},onload:function(){var ze=this.byteArray.subarray(this.start,this.end);this.finish(ze)},finish:function(ze){var Be=this;r.FS_createDataFile(this.name,null,ze,!0,!0,!0),r.removeRunDependency(`fp ${Be.name}`),this.requests[this.name]=null}};for(var pe=f.files,$e=0;$e<pe.length;++$e)new fe(pe[$e].start,pe[$e].end,pe[$e].audio||0).open("GET",pe[$e].filename);function Oe(ze){we(ze,"Loading data file failed."),we(ze.constructor.name===ArrayBuffer.name,"bad input to processPackageData");var Be=new Uint8Array(ze);fe.prototype.byteArray=Be;for(var V=f.files,le=0;le<V.length;++le)fe.prototype.requests[V[le].filename].onload();r.removeRunDependency("datafile_piper_phonemize.data")}r.addRunDependency("datafile_piper_phonemize.data"),r.preloadResults||(r.preloadResults={}),r.preloadResults[w]={fromCache:!1},ye?(Oe(ye),ye=null):te=Oe}r.calledRun?Ie():(r.preRun||(r.preRun=[]),r.preRun.push(Ie))};l({files:[{filename:"/espeak-ng-data/af_dict",start:0,end:121473},{filename:"/espeak-ng-data/am_dict",start:121473,end:185351},{filename:"/espeak-ng-data/an_dict",start:185351,end:192042},{filename:"/espeak-ng-data/ar_dict",start:192042,end:670207},{filename:"/espeak-ng-data/as_dict",start:670207,end:675212},{filename:"/espeak-ng-data/az_dict",start:675212,end:718985},{filename:"/espeak-ng-data/ba_dict",start:718985,end:721083},{filename:"/espeak-ng-data/be_dict",start:721083,end:723735},{filename:"/espeak-ng-data/bg_dict",start:723735,end:810786},{filename:"/espeak-ng-data/bn_dict",start:810786,end:900765},{filename:"/espeak-ng-data/bpy_dict",start:900765,end:905991},{filename:"/espeak-ng-data/bs_dict",start:905991,end:953059},{filename:"/espeak-ng-data/ca_dict",start:953059,end:998625},{filename:"/espeak-ng-data/chr_dict",start:998625,end:1001484},{filename:"/espeak-ng-data/cmn_dict",start:1001484,end:2567819},{filename:"/espeak-ng-data/cs_dict",start:2567819,end:2617464},{filename:"/espeak-ng-data/cv_dict",start:2617464,end:2618808},{filename:"/espeak-ng-data/cy_dict",start:2618808,end:2661938},{filename:"/espeak-ng-data/da_dict",start:2661938,end:2907225},{filename:"/espeak-ng-data/de_dict",start:2907225,end:2975501},{filename:"/espeak-ng-data/el_dict",start:2975501,end:3048342},{filename:"/espeak-ng-data/en_dict",start:3048342,end:3215286},{filename:"/espeak-ng-data/eo_dict",start:3215286,end:3219952},{filename:"/espeak-ng-data/es_dict",start:3219952,end:3269204},{filename:"/espeak-ng-data/et_dict",start:3269204,end:3313467},{filename:"/espeak-ng-data/eu_dict",start:3313467,end:3362308},{filename:"/espeak-ng-data/fa_dict",start:3362308,end:3655543},{filename:"/espeak-ng-data/fi_dict",start:3655543,end:3699471},{filename:"/espeak-ng-data/fr_dict",start:3699471,end:3763198},{filename:"/espeak-ng-data/ga_dict",start:3763198,end:3815871},{filename:"/espeak-ng-data/gd_dict",start:3815871,end:3864992},{filename:"/espeak-ng-data/gn_dict",start:3864992,end:3868240},{filename:"/espeak-ng-data/grc_dict",start:3868240,end:3871673},{filename:"/espeak-ng-data/gu_dict",start:3871673,end:3954153},{filename:"/espeak-ng-data/hak_dict",start:3954153,end:3957488},{filename:"/espeak-ng-data/haw_dict",start:3957488,end:3959931},{filename:"/espeak-ng-data/he_dict",start:3959931,end:3966894},{filename:"/espeak-ng-data/hi_dict",start:3966894,end:4059037},{filename:"/espeak-ng-data/hr_dict",start:4059037,end:4108425},{filename:"/espeak-ng-data/ht_dict",start:4108425,end:4110228},{filename:"/espeak-ng-data/hu_dict",start:4110228,end:4264013},{filename:"/espeak-ng-data/hy_dict",start:4264013,end:4326276},{filename:"/espeak-ng-data/ia_dict",start:4326276,end:4657551},{filename:"/espeak-ng-data/id_dict",start:4657551,end:4701009},{filename:"/espeak-ng-data/intonations",start:4701009,end:4703049},{filename:"/espeak-ng-data/io_dict",start:4703049,end:4705214},{filename:"/espeak-ng-data/is_dict",start:4705214,end:4749568},{filename:"/espeak-ng-data/it_dict",start:4749568,end:4902457},{filename:"/espeak-ng-data/ja_dict",start:4902457,end:4950109},{filename:"/espeak-ng-data/jbo_dict",start:4950109,end:4952352},{filename:"/espeak-ng-data/ka_dict",start:4952352,end:5040127},{filename:"/espeak-ng-data/kk_dict",start:5040127,end:5041986},{filename:"/espeak-ng-data/kl_dict",start:5041986,end:5044824},{filename:"/espeak-ng-data/kn_dict",start:5044824,end:5132652},{filename:"/espeak-ng-data/ko_dict",start:5132652,end:5180175},{filename:"/espeak-ng-data/kok_dict",start:5180175,end:5186569},{filename:"/espeak-ng-data/ku_dict",start:5186569,end:5188834},{filename:"/espeak-ng-data/ky_dict",start:5188834,end:5253811},{filename:"/espeak-ng-data/la_dict",start:5253811,end:5257617},{filename:"/espeak-ng-data/lang/aav/vi",start:5257617,end:5257728},{filename:"/espeak-ng-data/lang/aav/vi-VN-x-central",start:5257728,end:5257871},{filename:"/espeak-ng-data/lang/aav/vi-VN-x-south",start:5257871,end:5258013},{filename:"/espeak-ng-data/lang/art/eo",start:5258013,end:5258054},{filename:"/espeak-ng-data/lang/art/ia",start:5258054,end:5258083},{filename:"/espeak-ng-data/lang/art/io",start:5258083,end:5258133},{filename:"/espeak-ng-data/lang/art/jbo",start:5258133,end:5258202},{filename:"/espeak-ng-data/lang/art/lfn",start:5258202,end:5258337},{filename:"/espeak-ng-data/lang/art/piqd",start:5258337,end:5258393},{filename:"/espeak-ng-data/lang/art/py",start:5258393,end:5258533},{filename:"/espeak-ng-data/lang/art/qdb",start:5258533,end:5258590},{filename:"/espeak-ng-data/lang/art/qya",start:5258590,end:5258763},{filename:"/espeak-ng-data/lang/art/sjn",start:5258763,end:5258938},{filename:"/espeak-ng-data/lang/azc/nci",start:5258938,end:5259052},{filename:"/espeak-ng-data/lang/bat/lt",start:5259052,end:5259080},{filename:"/espeak-ng-data/lang/bat/ltg",start:5259080,end:5259392},{filename:"/espeak-ng-data/lang/bat/lv",start:5259392,end:5259621},{filename:"/espeak-ng-data/lang/bnt/sw",start:5259621,end:5259662},{filename:"/espeak-ng-data/lang/bnt/tn",start:5259662,end:5259704},{filename:"/espeak-ng-data/lang/ccs/ka",start:5259704,end:5259828},{filename:"/espeak-ng-data/lang/cel/cy",start:5259828,end:5259865},{filename:"/espeak-ng-data/lang/cel/ga",start:5259865,end:5259931},{filename:"/espeak-ng-data/lang/cel/gd",start:5259931,end:5259982},{filename:"/espeak-ng-data/lang/cus/om",start:5259982,end:5260021},{filename:"/espeak-ng-data/lang/dra/kn",start:5260021,end:5260076},{filename:"/espeak-ng-data/lang/dra/ml",start:5260076,end:5260133},{filename:"/espeak-ng-data/lang/dra/ta",start:5260133,end:5260184},{filename:"/espeak-ng-data/lang/dra/te",start:5260184,end:5260254},{filename:"/espeak-ng-data/lang/esx/kl",start:5260254,end:5260284},{filename:"/espeak-ng-data/lang/eu",start:5260284,end:5260338},{filename:"/espeak-ng-data/lang/gmq/da",start:5260338,end:5260381},{filename:"/espeak-ng-data/lang/gmq/is",start:5260381,end:5260408},{filename:"/espeak-ng-data/lang/gmq/nb",start:5260408,end:5260495},{filename:"/espeak-ng-data/lang/gmq/sv",start:5260495,end:5260520},{filename:"/espeak-ng-data/lang/gmw/af",start:5260520,end:5260643},{filename:"/espeak-ng-data/lang/gmw/de",start:5260643,end:5260685},{filename:"/espeak-ng-data/lang/gmw/en",start:5260685,end:5260825},{filename:"/espeak-ng-data/lang/gmw/en-029",start:5260825,end:5261160},{filename:"/espeak-ng-data/lang/gmw/en-GB-scotland",start:5261160,end:5261455},{filename:"/espeak-ng-data/lang/gmw/en-GB-x-gbclan",start:5261455,end:5261693},{filename:"/espeak-ng-data/lang/gmw/en-GB-x-gbcwmd",start:5261693,end:5261881},{filename:"/espeak-ng-data/lang/gmw/en-GB-x-rp",start:5261881,end:5262130},{filename:"/espeak-ng-data/lang/gmw/en-US",start:5262130,end:5262387},{filename:"/espeak-ng-data/lang/gmw/en-US-nyc",start:5262387,end:5262658},{filename:"/espeak-ng-data/lang/gmw/lb",start:5262658,end:5262689},{filename:"/espeak-ng-data/lang/gmw/nl",start:5262689,end:5262712},{filename:"/espeak-ng-data/lang/grk/el",start:5262712,end:5262735},{filename:"/espeak-ng-data/lang/grk/grc",start:5262735,end:5262834},{filename:"/espeak-ng-data/lang/inc/as",start:5262834,end:5262876},{filename:"/espeak-ng-data/lang/inc/bn",start:5262876,end:5262901},{filename:"/espeak-ng-data/lang/inc/bpy",start:5262901,end:5262940},{filename:"/espeak-ng-data/lang/inc/gu",start:5262940,end:5262982},{filename:"/espeak-ng-data/lang/inc/hi",start:5262982,end:5263005},{filename:"/espeak-ng-data/lang/inc/kok",start:5263005,end:5263031},{filename:"/espeak-ng-data/lang/inc/mr",start:5263031,end:5263072},{filename:"/espeak-ng-data/lang/inc/ne",start:5263072,end:5263109},{filename:"/espeak-ng-data/lang/inc/or",start:5263109,end:5263148},{filename:"/espeak-ng-data/lang/inc/pa",start:5263148,end:5263173},{filename:"/espeak-ng-data/lang/inc/sd",start:5263173,end:5263239},{filename:"/espeak-ng-data/lang/inc/si",start:5263239,end:5263294},{filename:"/espeak-ng-data/lang/inc/ur",start:5263294,end:5263388},{filename:"/espeak-ng-data/lang/ine/hy",start:5263388,end:5263449},{filename:"/espeak-ng-data/lang/ine/hyw",start:5263449,end:5263814},{filename:"/espeak-ng-data/lang/ine/sq",start:5263814,end:5263917},{filename:"/espeak-ng-data/lang/ira/fa",start:5263917,end:5264007},{filename:"/espeak-ng-data/lang/ira/fa-Latn",start:5264007,end:5264276},{filename:"/espeak-ng-data/lang/ira/ku",start:5264276,end:5264316},{filename:"/espeak-ng-data/lang/iro/chr",start:5264316,end:5264885},{filename:"/espeak-ng-data/lang/itc/la",start:5264885,end:5265182},{filename:"/espeak-ng-data/lang/jpx/ja",start:5265182,end:5265234},{filename:"/espeak-ng-data/lang/ko",start:5265234,end:5265285},{filename:"/espeak-ng-data/lang/map/haw",start:5265285,end:5265327},{filename:"/espeak-ng-data/lang/miz/mto",start:5265327,end:5265510},{filename:"/espeak-ng-data/lang/myn/quc",start:5265510,end:5265720},{filename:"/espeak-ng-data/lang/poz/id",start:5265720,end:5265854},{filename:"/espeak-ng-data/lang/poz/mi",start:5265854,end:5266221},{filename:"/espeak-ng-data/lang/poz/ms",start:5266221,end:5266651},{filename:"/espeak-ng-data/lang/qu",start:5266651,end:5266739},{filename:"/espeak-ng-data/lang/roa/an",start:5266739,end:5266766},{filename:"/espeak-ng-data/lang/roa/ca",start:5266766,end:5266791},{filename:"/espeak-ng-data/lang/roa/es",start:5266791,end:5266854},{filename:"/espeak-ng-data/lang/roa/es-419",start:5266854,end:5267021},{filename:"/espeak-ng-data/lang/roa/fr",start:5267021,end:5267100},{filename:"/espeak-ng-data/lang/roa/fr-BE",start:5267100,end:5267184},{filename:"/espeak-ng-data/lang/roa/fr-CH",start:5267184,end:5267270},{filename:"/espeak-ng-data/lang/roa/ht",start:5267270,end:5267410},{filename:"/espeak-ng-data/lang/roa/it",start:5267410,end:5267519},{filename:"/espeak-ng-data/lang/roa/pap",start:5267519,end:5267581},{filename:"/espeak-ng-data/lang/roa/pt",start:5267581,end:5267676},{filename:"/espeak-ng-data/lang/roa/pt-BR",start:5267676,end:5267785},{filename:"/espeak-ng-data/lang/roa/ro",start:5267785,end:5267811},{filename:"/espeak-ng-data/lang/sai/gn",start:5267811,end:5267858},{filename:"/espeak-ng-data/lang/sem/am",start:5267858,end:5267899},{filename:"/espeak-ng-data/lang/sem/ar",start:5267899,end:5267949},{filename:"/espeak-ng-data/lang/sem/he",start:5267949,end:5267989},{filename:"/espeak-ng-data/lang/sem/mt",start:5267989,end:5268030},{filename:"/espeak-ng-data/lang/sit/cmn",start:5268030,end:5268716},{filename:"/espeak-ng-data/lang/sit/cmn-Latn-pinyin",start:5268716,end:5268877},{filename:"/espeak-ng-data/lang/sit/hak",start:5268877,end:5269005},{filename:"/espeak-ng-data/lang/sit/my",start:5269005,end:5269061},{filename:"/espeak-ng-data/lang/sit/yue",start:5269061,end:5269255},{filename:"/espeak-ng-data/lang/sit/yue-Latn-jyutping",start:5269255,end:5269468},{filename:"/espeak-ng-data/lang/tai/shn",start:5269468,end:5269560},{filename:"/espeak-ng-data/lang/tai/th",start:5269560,end:5269597},{filename:"/espeak-ng-data/lang/trk/az",start:5269597,end:5269642},{filename:"/espeak-ng-data/lang/trk/ba",start:5269642,end:5269667},{filename:"/espeak-ng-data/lang/trk/cv",start:5269667,end:5269707},{filename:"/espeak-ng-data/lang/trk/kk",start:5269707,end:5269747},{filename:"/espeak-ng-data/lang/trk/ky",start:5269747,end:5269790},{filename:"/espeak-ng-data/lang/trk/nog",start:5269790,end:5269829},{filename:"/espeak-ng-data/lang/trk/tk",start:5269829,end:5269854},{filename:"/espeak-ng-data/lang/trk/tr",start:5269854,end:5269879},{filename:"/espeak-ng-data/lang/trk/tt",start:5269879,end:5269902},{filename:"/espeak-ng-data/lang/trk/ug",start:5269902,end:5269926},{filename:"/espeak-ng-data/lang/trk/uz",start:5269926,end:5269965},{filename:"/espeak-ng-data/lang/urj/et",start:5269965,end:5270202},{filename:"/espeak-ng-data/lang/urj/fi",start:5270202,end:5270439},{filename:"/espeak-ng-data/lang/urj/hu",start:5270439,end:5270512},{filename:"/espeak-ng-data/lang/urj/smj",start:5270512,end:5270557},{filename:"/espeak-ng-data/lang/zle/be",start:5270557,end:5270609},{filename:"/espeak-ng-data/lang/zle/ru",start:5270609,end:5270666},{filename:"/espeak-ng-data/lang/zle/ru-LV",start:5270666,end:5270946},{filename:"/espeak-ng-data/lang/zle/ru-cl",start:5270946,end:5271037},{filename:"/espeak-ng-data/lang/zle/uk",start:5271037,end:5271134},{filename:"/espeak-ng-data/lang/zls/bg",start:5271134,end:5271245},{filename:"/espeak-ng-data/lang/zls/bs",start:5271245,end:5271475},{filename:"/espeak-ng-data/lang/zls/hr",start:5271475,end:5271737},{filename:"/espeak-ng-data/lang/zls/mk",start:5271737,end:5271765},{filename:"/espeak-ng-data/lang/zls/sl",start:5271765,end:5271808},{filename:"/espeak-ng-data/lang/zls/sr",start:5271808,end:5272058},{filename:"/espeak-ng-data/lang/zlw/cs",start:5272058,end:5272081},{filename:"/espeak-ng-data/lang/zlw/pl",start:5272081,end:5272119},{filename:"/espeak-ng-data/lang/zlw/sk",start:5272119,end:5272143},{filename:"/espeak-ng-data/lb_dict",start:5272143,end:5960074},{filename:"/espeak-ng-data/lfn_dict",start:5960074,end:5962867},{filename:"/espeak-ng-data/lt_dict",start:5962867,end:6012757},{filename:"/espeak-ng-data/lv_dict",start:6012757,end:6079094},{filename:"/espeak-ng-data/mbrola_ph/af1_phtrans",start:6079094,end:6080730},{filename:"/espeak-ng-data/mbrola_ph/ar1_phtrans",start:6080730,end:6082342},{filename:"/espeak-ng-data/mbrola_ph/ar2_phtrans",start:6082342,end:6083954},{filename:"/espeak-ng-data/mbrola_ph/ca_phtrans",start:6083954,end:6085950},{filename:"/espeak-ng-data/mbrola_ph/cmn_phtrans",start:6085950,end:6087442},{filename:"/espeak-ng-data/mbrola_ph/cr1_phtrans",start:6087442,end:6089606},{filename:"/espeak-ng-data/mbrola_ph/cs_phtrans",start:6089606,end:6090186},{filename:"/espeak-ng-data/mbrola_ph/de2_phtrans",start:6090186,end:6091918},{filename:"/espeak-ng-data/mbrola_ph/de4_phtrans",start:6091918,end:6093722},{filename:"/espeak-ng-data/mbrola_ph/de6_phtrans",start:6093722,end:6095118},{filename:"/espeak-ng-data/mbrola_ph/de8_phtrans",start:6095118,end:6096274},{filename:"/espeak-ng-data/mbrola_ph/ee1_phtrans",start:6096274,end:6097718},{filename:"/espeak-ng-data/mbrola_ph/en1_phtrans",start:6097718,end:6098514},{filename:"/espeak-ng-data/mbrola_ph/es3_phtrans",start:6098514,end:6099574},{filename:"/espeak-ng-data/mbrola_ph/es4_phtrans",start:6099574,end:6100682},{filename:"/espeak-ng-data/mbrola_ph/es_phtrans",start:6100682,end:6102414},{filename:"/espeak-ng-data/mbrola_ph/fr_phtrans",start:6102414,end:6104386},{filename:"/espeak-ng-data/mbrola_ph/gr1_phtrans",start:6104386,end:6106598},{filename:"/espeak-ng-data/mbrola_ph/gr2_phtrans",start:6106598,end:6108810},{filename:"/espeak-ng-data/mbrola_ph/grc-de6_phtrans",start:6108810,end:6109294},{filename:"/espeak-ng-data/mbrola_ph/he_phtrans",start:6109294,end:6110042},{filename:"/espeak-ng-data/mbrola_ph/hn1_phtrans",start:6110042,end:6110574},{filename:"/espeak-ng-data/mbrola_ph/hu1_phtrans",start:6110574,end:6112018},{filename:"/espeak-ng-data/mbrola_ph/ic1_phtrans",start:6112018,end:6113150},{filename:"/espeak-ng-data/mbrola_ph/id1_phtrans",start:6113150,end:6114858},{filename:"/espeak-ng-data/mbrola_ph/in_phtrans",start:6114858,end:6116302},{filename:"/espeak-ng-data/mbrola_ph/ir1_phtrans",start:6116302,end:6122114},{filename:"/espeak-ng-data/mbrola_ph/it1_phtrans",start:6122114,end:6123438},{filename:"/espeak-ng-data/mbrola_ph/it3_phtrans",start:6123438,end:6124330},{filename:"/espeak-ng-data/mbrola_ph/jp_phtrans",start:6124330,end:6125366},{filename:"/espeak-ng-data/mbrola_ph/la1_phtrans",start:6125366,end:6126114},{filename:"/espeak-ng-data/mbrola_ph/lt_phtrans",start:6126114,end:6127174},{filename:"/espeak-ng-data/mbrola_ph/ma1_phtrans",start:6127174,end:6128114},{filename:"/espeak-ng-data/mbrola_ph/mx1_phtrans",start:6128114,end:6129918},{filename:"/espeak-ng-data/mbrola_ph/mx2_phtrans",start:6129918,end:6131746},{filename:"/espeak-ng-data/mbrola_ph/nl_phtrans",start:6131746,end:6133430},{filename:"/espeak-ng-data/mbrola_ph/nz1_phtrans",start:6133430,end:6134154},{filename:"/espeak-ng-data/mbrola_ph/pl1_phtrans",start:6134154,end:6135742},{filename:"/espeak-ng-data/mbrola_ph/pt1_phtrans",start:6135742,end:6137834},{filename:"/espeak-ng-data/mbrola_ph/ptbr4_phtrans",start:6137834,end:6140190},{filename:"/espeak-ng-data/mbrola_ph/ptbr_phtrans",start:6140190,end:6142714},{filename:"/espeak-ng-data/mbrola_ph/ro1_phtrans",start:6142714,end:6144878},{filename:"/espeak-ng-data/mbrola_ph/sv2_phtrans",start:6144878,end:6146466},{filename:"/espeak-ng-data/mbrola_ph/sv_phtrans",start:6146466,end:6148054},{filename:"/espeak-ng-data/mbrola_ph/tl1_phtrans",start:6148054,end:6148826},{filename:"/espeak-ng-data/mbrola_ph/tr1_phtrans",start:6148826,end:6149190},{filename:"/espeak-ng-data/mbrola_ph/us3_phtrans",start:6149190,end:6150346},{filename:"/espeak-ng-data/mbrola_ph/us_phtrans",start:6150346,end:6151574},{filename:"/espeak-ng-data/mbrola_ph/vz_phtrans",start:6151574,end:6153858},{filename:"/espeak-ng-data/mi_dict",start:6153858,end:6155204},{filename:"/espeak-ng-data/mk_dict",start:6155204,end:6219063},{filename:"/espeak-ng-data/ml_dict",start:6219063,end:6311408},{filename:"/espeak-ng-data/mr_dict",start:6311408,end:6398799},{filename:"/espeak-ng-data/ms_dict",start:6398799,end:6452340},{filename:"/espeak-ng-data/mt_dict",start:6452340,end:6456724},{filename:"/espeak-ng-data/mto_dict",start:6456724,end:6460684},{filename:"/espeak-ng-data/my_dict",start:6460684,end:6556632},{filename:"/espeak-ng-data/nci_dict",start:6556632,end:6558166},{filename:"/espeak-ng-data/ne_dict",start:6558166,end:6653543},{filename:"/espeak-ng-data/nl_dict",start:6653543,end:6719522},{filename:"/espeak-ng-data/no_dict",start:6719522,end:6723700},{filename:"/espeak-ng-data/nog_dict",start:6723700,end:6726994},{filename:"/espeak-ng-data/om_dict",start:6726994,end:6729296},{filename:"/espeak-ng-data/or_dict",start:6729296,end:6818542},{filename:"/espeak-ng-data/pa_dict",start:6818542,end:6898495},{filename:"/espeak-ng-data/pap_dict",start:6898495,end:6900623},{filename:"/espeak-ng-data/phondata",start:6900623,end:7451047},{filename:"/espeak-ng-data/phondata-manifest",start:7451047,end:7472868},{filename:"/espeak-ng-data/phonindex",start:7472868,end:7511942},{filename:"/espeak-ng-data/phontab",start:7511942,end:7567738},{filename:"/espeak-ng-data/piqd_dict",start:7567738,end:7569448},{filename:"/espeak-ng-data/pl_dict",start:7569448,end:7646178},{filename:"/espeak-ng-data/pt_dict",start:7646178,end:7713995},{filename:"/espeak-ng-data/py_dict",start:7713995,end:7716404},{filename:"/espeak-ng-data/qdb_dict",start:7716404,end:7719432},{filename:"/espeak-ng-data/qu_dict",start:7719432,end:7721351},{filename:"/espeak-ng-data/quc_dict",start:7721351,end:7722801},{filename:"/espeak-ng-data/qya_dict",start:7722801,end:7724740},{filename:"/espeak-ng-data/ro_dict",start:7724740,end:7793278},{filename:"/espeak-ng-data/ru_dict",start:7793278,end:16325670},{filename:"/espeak-ng-data/sd_dict",start:16325670,end:16385598},{filename:"/espeak-ng-data/shn_dict",start:16385598,end:16473770},{filename:"/espeak-ng-data/si_dict",start:16473770,end:16559154},{filename:"/espeak-ng-data/sjn_dict",start:16559154,end:16560937},{filename:"/espeak-ng-data/sk_dict",start:16560937,end:16610939},{filename:"/espeak-ng-data/sl_dict",start:16610939,end:16655986},{filename:"/espeak-ng-data/smj_dict",start:16655986,end:16691081},{filename:"/espeak-ng-data/sq_dict",start:16691081,end:16736084},{filename:"/espeak-ng-data/sr_dict",start:16736084,end:16782916},{filename:"/espeak-ng-data/sv_dict",start:16782916,end:16830752},{filename:"/espeak-ng-data/sw_dict",start:16830752,end:16878556},{filename:"/espeak-ng-data/ta_dict",start:16878556,end:17088109},{filename:"/espeak-ng-data/te_dict",start:17088109,end:17182946},{filename:"/espeak-ng-data/th_dict",start:17182946,end:17185247},{filename:"/espeak-ng-data/tk_dict",start:17185247,end:17206115},{filename:"/espeak-ng-data/tn_dict",start:17206115,end:17209187},{filename:"/espeak-ng-data/tr_dict",start:17209187,end:17255980},{filename:"/espeak-ng-data/tt_dict",start:17255980,end:17258101},{filename:"/espeak-ng-data/ug_dict",start:17258101,end:17260171},{filename:"/espeak-ng-data/uk_dict",start:17260171,end:17263663},{filename:"/espeak-ng-data/ur_dict",start:17263663,end:17397219},{filename:"/espeak-ng-data/uz_dict",start:17397219,end:17399759},{filename:"/espeak-ng-data/vi_dict",start:17399759,end:17452367},{filename:"/espeak-ng-data/voices/!v/Alex",start:17452367,end:17452495},{filename:"/espeak-ng-data/voices/!v/Alicia",start:17452495,end:17452969},{filename:"/espeak-ng-data/voices/!v/Andrea",start:17452969,end:17453326},{filename:"/espeak-ng-data/voices/!v/Andy",start:17453326,end:17453646},{filename:"/espeak-ng-data/voices/!v/Annie",start:17453646,end:17453961},{filename:"/espeak-ng-data/voices/!v/AnxiousAndy",start:17453961,end:17454322},{filename:"/espeak-ng-data/voices/!v/Demonic",start:17454322,end:17458180},{filename:"/espeak-ng-data/voices/!v/Denis",start:17458180,end:17458485},{filename:"/espeak-ng-data/voices/!v/Diogo",start:17458485,end:17458864},{filename:"/espeak-ng-data/voices/!v/Gene",start:17458864,end:17459145},{filename:"/espeak-ng-data/voices/!v/Gene2",start:17459145,end:17459428},{filename:"/espeak-ng-data/voices/!v/Henrique",start:17459428,end:17459809},{filename:"/espeak-ng-data/voices/!v/Hugo",start:17459809,end:17460187},{filename:"/espeak-ng-data/voices/!v/Jacky",start:17460187,end:17460454},{filename:"/espeak-ng-data/voices/!v/Lee",start:17460454,end:17460792},{filename:"/espeak-ng-data/voices/!v/Marco",start:17460792,end:17461259},{filename:"/espeak-ng-data/voices/!v/Mario",start:17461259,end:17461529},{filename:"/espeak-ng-data/voices/!v/Michael",start:17461529,end:17461799},{filename:"/espeak-ng-data/voices/!v/Mike",start:17461799,end:17461911},{filename:"/espeak-ng-data/voices/!v/Mr serious",start:17461911,end:17465104},{filename:"/espeak-ng-data/voices/!v/Nguyen",start:17465104,end:17465384},{filename:"/espeak-ng-data/voices/!v/Reed",start:17465384,end:17465586},{filename:"/espeak-ng-data/voices/!v/RicishayMax",start:17465586,end:17465819},{filename:"/espeak-ng-data/voices/!v/RicishayMax2",start:17465819,end:17466254},{filename:"/espeak-ng-data/voices/!v/RicishayMax3",start:17466254,end:17466689},{filename:"/espeak-ng-data/voices/!v/Storm",start:17466689,end:17467109},{filename:"/espeak-ng-data/voices/!v/Tweaky",start:17467109,end:17470298},{filename:"/espeak-ng-data/voices/!v/UniRobot",start:17470298,end:17470715},{filename:"/espeak-ng-data/voices/!v/adam",start:17470715,end:17470790},{filename:"/espeak-ng-data/voices/!v/anika",start:17470790,end:17471283},{filename:"/espeak-ng-data/voices/!v/anikaRobot",start:17471283,end:17471795},{filename:"/espeak-ng-data/voices/!v/announcer",start:17471795,end:17472095},{filename:"/espeak-ng-data/voices/!v/antonio",start:17472095,end:17472476},{filename:"/espeak-ng-data/voices/!v/aunty",start:17472476,end:17472834},{filename:"/espeak-ng-data/voices/!v/belinda",start:17472834,end:17473174},{filename:"/espeak-ng-data/voices/!v/benjamin",start:17473174,end:17473375},{filename:"/espeak-ng-data/voices/!v/boris",start:17473375,end:17473599},{filename:"/espeak-ng-data/voices/!v/caleb",start:17473599,end:17473656},{filename:"/espeak-ng-data/voices/!v/croak",start:17473656,end:17473749},{filename:"/espeak-ng-data/voices/!v/david",start:17473749,end:17473861},{filename:"/espeak-ng-data/voices/!v/ed",start:17473861,end:17474148},{filename:"/espeak-ng-data/voices/!v/edward",start:17474148,end:17474299},{filename:"/espeak-ng-data/voices/!v/edward2",start:17474299,end:17474451},{filename:"/espeak-ng-data/voices/!v/f1",start:17474451,end:17474775},{filename:"/espeak-ng-data/voices/!v/f2",start:17474775,end:17475132},{filename:"/espeak-ng-data/voices/!v/f3",start:17475132,end:17475507},{filename:"/espeak-ng-data/voices/!v/f4",start:17475507,end:17475857},{filename:"/espeak-ng-data/voices/!v/f5",start:17475857,end:17476289},{filename:"/espeak-ng-data/voices/!v/fast",start:17476289,end:17476438},{filename:"/espeak-ng-data/voices/!v/grandma",start:17476438,end:17476701},{filename:"/espeak-ng-data/voices/!v/grandpa",start:17476701,end:17476957},{filename:"/espeak-ng-data/voices/!v/gustave",start:17476957,end:17477210},{filename:"/espeak-ng-data/voices/!v/ian",start:17477210,end:17480378},{filename:"/espeak-ng-data/voices/!v/iven",start:17480378,end:17480639},{filename:"/espeak-ng-data/voices/!v/iven2",start:17480639,end:17480918},{filename:"/espeak-ng-data/voices/!v/iven3",start:17480918,end:17481180},{filename:"/espeak-ng-data/voices/!v/iven4",start:17481180,end:17481441},{filename:"/espeak-ng-data/voices/!v/john",start:17481441,end:17484627},{filename:"/espeak-ng-data/voices/!v/kaukovalta",start:17484627,end:17484988},{filename:"/espeak-ng-data/voices/!v/klatt",start:17484988,end:17485026},{filename:"/espeak-ng-data/voices/!v/klatt2",start:17485026,end:17485064},{filename:"/espeak-ng-data/voices/!v/klatt3",start:17485064,end:17485103},{filename:"/espeak-ng-data/voices/!v/klatt4",start:17485103,end:17485142},{filename:"/espeak-ng-data/voices/!v/klatt5",start:17485142,end:17485181},{filename:"/espeak-ng-data/voices/!v/klatt6",start:17485181,end:17485220},{filename:"/espeak-ng-data/voices/!v/linda",start:17485220,end:17485570},{filename:"/espeak-ng-data/voices/!v/m1",start:17485570,end:17485905},{filename:"/espeak-ng-data/voices/!v/m2",start:17485905,end:17486169},{filename:"/espeak-ng-data/voices/!v/m3",start:17486169,end:17486469},{filename:"/espeak-ng-data/voices/!v/m4",start:17486469,end:17486759},{filename:"/espeak-ng-data/voices/!v/m5",start:17486759,end:17487021},{filename:"/espeak-ng-data/voices/!v/m6",start:17487021,end:17487209},{filename:"/espeak-ng-data/voices/!v/m7",start:17487209,end:17487463},{filename:"/espeak-ng-data/voices/!v/m8",start:17487463,end:17487747},{filename:"/espeak-ng-data/voices/!v/marcelo",start:17487747,end:17487998},{filename:"/espeak-ng-data/voices/!v/max",start:17487998,end:17488223},{filename:"/espeak-ng-data/voices/!v/michel",start:17488223,end:17488627},{filename:"/espeak-ng-data/voices/!v/miguel",start:17488627,end:17489009},{filename:"/espeak-ng-data/voices/!v/mike2",start:17489009,end:17489197},{filename:"/espeak-ng-data/voices/!v/norbert",start:17489197,end:17492386},{filename:"/espeak-ng-data/voices/!v/pablo",start:17492386,end:17495528},{filename:"/espeak-ng-data/voices/!v/paul",start:17495528,end:17495812},{filename:"/espeak-ng-data/voices/!v/pedro",start:17495812,end:17496164},{filename:"/espeak-ng-data/voices/!v/quincy",start:17496164,end:17496518},{filename:"/espeak-ng-data/voices/!v/rob",start:17496518,end:17496783},{filename:"/espeak-ng-data/voices/!v/robert",start:17496783,end:17497057},{filename:"/espeak-ng-data/voices/!v/robosoft",start:17497057,end:17497508},{filename:"/espeak-ng-data/voices/!v/robosoft2",start:17497508,end:17497962},{filename:"/espeak-ng-data/voices/!v/robosoft3",start:17497962,end:17498417},{filename:"/espeak-ng-data/voices/!v/robosoft4",start:17498417,end:17498864},{filename:"/espeak-ng-data/voices/!v/robosoft5",start:17498864,end:17499309},{filename:"/espeak-ng-data/voices/!v/robosoft6",start:17499309,end:17499596},{filename:"/espeak-ng-data/voices/!v/robosoft7",start:17499596,end:17500006},{filename:"/espeak-ng-data/voices/!v/robosoft8",start:17500006,end:17500249},{filename:"/espeak-ng-data/voices/!v/sandro",start:17500249,end:17500779},{filename:"/espeak-ng-data/voices/!v/shelby",start:17500779,end:17501059},{filename:"/espeak-ng-data/voices/!v/steph",start:17501059,end:17501423},{filename:"/espeak-ng-data/voices/!v/steph2",start:17501423,end:17501790},{filename:"/espeak-ng-data/voices/!v/steph3",start:17501790,end:17502167},{filename:"/espeak-ng-data/voices/!v/travis",start:17502167,end:17502550},{filename:"/espeak-ng-data/voices/!v/victor",start:17502550,end:17502803},{filename:"/espeak-ng-data/voices/!v/whisper",start:17502803,end:17502989},{filename:"/espeak-ng-data/voices/!v/whisperf",start:17502989,end:17503381},{filename:"/espeak-ng-data/voices/!v/zac",start:17503381,end:17503656},{filename:"/espeak-ng-data/voices/mb/mb-af1",start:17503656,end:17503744},{filename:"/espeak-ng-data/voices/mb/mb-af1-en",start:17503744,end:17503827},{filename:"/espeak-ng-data/voices/mb/mb-ar1",start:17503827,end:17503911},{filename:"/espeak-ng-data/voices/mb/mb-ar2",start:17503911,end:17503995},{filename:"/espeak-ng-data/voices/mb/mb-br1",start:17503995,end:17504127},{filename:"/espeak-ng-data/voices/mb/mb-br2",start:17504127,end:17504263},{filename:"/espeak-ng-data/voices/mb/mb-br3",start:17504263,end:17504395},{filename:"/espeak-ng-data/voices/mb/mb-br4",start:17504395,end:17504531},{filename:"/espeak-ng-data/voices/mb/mb-ca1",start:17504531,end:17504636},{filename:"/espeak-ng-data/voices/mb/mb-ca2",start:17504636,end:17504741},{filename:"/espeak-ng-data/voices/mb/mb-cn1",start:17504741,end:17504833},{filename:"/espeak-ng-data/voices/mb/mb-cr1",start:17504833,end:17504944},{filename:"/espeak-ng-data/voices/mb/mb-cz1",start:17504944,end:17505014},{filename:"/espeak-ng-data/voices/mb/mb-cz2",start:17505014,end:17505096},{filename:"/espeak-ng-data/voices/mb/mb-de1",start:17505096,end:17505240},{filename:"/espeak-ng-data/voices/mb/mb-de1-en",start:17505240,end:17505336},{filename:"/espeak-ng-data/voices/mb/mb-de2",start:17505336,end:17505464},{filename:"/espeak-ng-data/voices/mb/mb-de2-en",start:17505464,end:17505544},{filename:"/espeak-ng-data/voices/mb/mb-de3",start:17505544,end:17505643},{filename:"/espeak-ng-data/voices/mb/mb-de3-en",start:17505643,end:17505739},{filename:"/espeak-ng-data/voices/mb/mb-de4",start:17505739,end:17505868},{filename:"/espeak-ng-data/voices/mb/mb-de4-en",start:17505868,end:17505949},{filename:"/espeak-ng-data/voices/mb/mb-de5",start:17505949,end:17506185},{filename:"/espeak-ng-data/voices/mb/mb-de5-en",start:17506185,end:17506275},{filename:"/espeak-ng-data/voices/mb/mb-de6",start:17506275,end:17506397},{filename:"/espeak-ng-data/voices/mb/mb-de6-en",start:17506397,end:17506471},{filename:"/espeak-ng-data/voices/mb/mb-de6-grc",start:17506471,end:17506554},{filename:"/espeak-ng-data/voices/mb/mb-de7",start:17506554,end:17506704},{filename:"/espeak-ng-data/voices/mb/mb-de8",start:17506704,end:17506775},{filename:"/espeak-ng-data/voices/mb/mb-ee1",start:17506775,end:17506872},{filename:"/espeak-ng-data/voices/mb/mb-en1",start:17506872,end:17507003},{filename:"/espeak-ng-data/voices/mb/mb-es1",start:17507003,end:17507117},{filename:"/espeak-ng-data/voices/mb/mb-es2",start:17507117,end:17507225},{filename:"/espeak-ng-data/voices/mb/mb-es3",start:17507225,end:17507329},{filename:"/espeak-ng-data/voices/mb/mb-es4",start:17507329,end:17507417},{filename:"/espeak-ng-data/voices/mb/mb-fr1",start:17507417,end:17507583},{filename:"/espeak-ng-data/voices/mb/mb-fr1-en",start:17507583,end:17507687},{filename:"/espeak-ng-data/voices/mb/mb-fr2",start:17507687,end:17507790},{filename:"/espeak-ng-data/voices/mb/mb-fr3",start:17507790,end:17507890},{filename:"/espeak-ng-data/voices/mb/mb-fr4",start:17507890,end:17508017},{filename:"/espeak-ng-data/voices/mb/mb-fr4-en",start:17508017,end:17508124},{filename:"/espeak-ng-data/voices/mb/mb-fr5",start:17508124,end:17508224},{filename:"/espeak-ng-data/voices/mb/mb-fr6",start:17508224,end:17508324},{filename:"/espeak-ng-data/voices/mb/mb-fr7",start:17508324,end:17508407},{filename:"/espeak-ng-data/voices/mb/mb-gr1",start:17508407,end:17508501},{filename:"/espeak-ng-data/voices/mb/mb-gr2",start:17508501,end:17508595},{filename:"/espeak-ng-data/voices/mb/mb-gr2-en",start:17508595,end:17508683},{filename:"/espeak-ng-data/voices/mb/mb-hb1",start:17508683,end:17508751},{filename:"/espeak-ng-data/voices/mb/mb-hb2",start:17508751,end:17508834},{filename:"/espeak-ng-data/voices/mb/mb-hu1",start:17508834,end:17508936},{filename:"/espeak-ng-data/voices/mb/mb-hu1-en",start:17508936,end:17509033},{filename:"/espeak-ng-data/voices/mb/mb-ic1",start:17509033,end:17509121},{filename:"/espeak-ng-data/voices/mb/mb-id1",start:17509121,end:17509222},{filename:"/espeak-ng-data/voices/mb/mb-in1",start:17509222,end:17509291},{filename:"/espeak-ng-data/voices/mb/mb-in2",start:17509291,end:17509376},{filename:"/espeak-ng-data/voices/mb/mb-ir1",start:17509376,end:17510129},{filename:"/espeak-ng-data/voices/mb/mb-it1",start:17510129,end:17510213},{filename:"/espeak-ng-data/voices/mb/mb-it2",start:17510213,end:17510300},{filename:"/espeak-ng-data/voices/mb/mb-it3",start:17510300,end:17510442},{filename:"/espeak-ng-data/voices/mb/mb-it4",start:17510442,end:17510587},{filename:"/espeak-ng-data/voices/mb/mb-jp1",start:17510587,end:17510658},{filename:"/espeak-ng-data/voices/mb/mb-jp2",start:17510658,end:17510759},{filename:"/espeak-ng-data/voices/mb/mb-jp3",start:17510759,end:17510846},{filename:"/espeak-ng-data/voices/mb/mb-la1",start:17510846,end:17510929},{filename:"/espeak-ng-data/voices/mb/mb-lt1",start:17510929,end:17511016},{filename:"/espeak-ng-data/voices/mb/mb-lt2",start:17511016,end:17511103},{filename:"/espeak-ng-data/voices/mb/mb-ma1",start:17511103,end:17511201},{filename:"/espeak-ng-data/voices/mb/mb-mx1",start:17511201,end:17511321},{filename:"/espeak-ng-data/voices/mb/mb-mx2",start:17511321,end:17511441},{filename:"/espeak-ng-data/voices/mb/mb-nl1",start:17511441,end:17511510},{filename:"/espeak-ng-data/voices/mb/mb-nl2",start:17511510,end:17511606},{filename:"/espeak-ng-data/voices/mb/mb-nl2-en",start:17511606,end:17511697},{filename:"/espeak-ng-data/voices/mb/mb-nl3",start:17511697,end:17511782},{filename:"/espeak-ng-data/voices/mb/mb-nz1",start:17511782,end:17511850},{filename:"/espeak-ng-data/voices/mb/mb-pl1",start:17511850,end:17511949},{filename:"/espeak-ng-data/voices/mb/mb-pl1-en",start:17511949,end:17512031},{filename:"/espeak-ng-data/voices/mb/mb-pt1",start:17512031,end:17512162},{filename:"/espeak-ng-data/voices/mb/mb-ro1",start:17512162,end:17512249},{filename:"/espeak-ng-data/voices/mb/mb-ro1-en",start:17512249,end:17512330},{filename:"/espeak-ng-data/voices/mb/mb-sw1",start:17512330,end:17512428},{filename:"/espeak-ng-data/voices/mb/mb-sw1-en",start:17512428,end:17512521},{filename:"/espeak-ng-data/voices/mb/mb-sw2",start:17512521,end:17512623},{filename:"/espeak-ng-data/voices/mb/mb-sw2-en",start:17512623,end:17512722},{filename:"/espeak-ng-data/voices/mb/mb-tl1",start:17512722,end:17512807},{filename:"/espeak-ng-data/voices/mb/mb-tr1",start:17512807,end:17512892},{filename:"/espeak-ng-data/voices/mb/mb-tr2",start:17512892,end:17513006},{filename:"/espeak-ng-data/voices/mb/mb-us1",start:17513006,end:17513176},{filename:"/espeak-ng-data/voices/mb/mb-us2",start:17513176,end:17513354},{filename:"/espeak-ng-data/voices/mb/mb-us3",start:17513354,end:17513534},{filename:"/espeak-ng-data/voices/mb/mb-vz1",start:17513534,end:17513678},{filename:"/espeak-ng-data/yue_dict",start:17513678,end:18077249}],remote_package_size:18077249})}})();var i=Object.assign({},r),s=[],u="./this.program",d=(l,f)=>{throw f},c=typeof window=="object",m=typeof importScripts=="function",g=typeof process=="object"&&typeof process.versions=="object"&&typeof process.versions.node=="string",y="";function b(l){return r.locateFile?r.locateFile(l,y):y+l}var v,I,z;if(g){var S=Ot("fs"),k=Ot("path");m?y=k.dirname(y)+"/":y=__dirname+"/",v=(l,f)=>(l=Fe(l)?new URL(l):k.normalize(l),S.readFileSync(l,f?void 0:"utf8")),z=l=>{var f=v(l,!0);return f.buffer||(f=new Uint8Array(f)),f},I=(l,f,w,x=!0)=>{l=Fe(l)?new URL(l):k.normalize(l),S.readFile(l,x?void 0:"utf8",(A,B)=>{A?w(A):f(x?B.buffer:B)})},!r.thisProgram&&process.argv.length>1&&(u=process.argv[1].replace(/\\/g,"/")),s=process.argv.slice(2),d=(l,f)=>{throw process.exitCode=l,f},r.inspect=()=>"[Emscripten Module object]"}else(c||m)&&(m?y=self.location.href:typeof document<"u"&&document.currentScript&&(y=document.currentScript.src),e&&(y=e),y.indexOf("blob:")!==0?y=y.substr(0,y.replace(/[?#].*/,"").lastIndexOf("/")+1):y="",v=l=>{var f=new XMLHttpRequest;return f.open("GET",l,!1),f.send(null),f.responseText},m&&(z=l=>{var f=new XMLHttpRequest;return f.open("GET",l,!1),f.responseType="arraybuffer",f.send(null),new Uint8Array(f.response)}),I=(l,f,w)=>{var x=new XMLHttpRequest;x.open("GET",l,!0),x.responseType="arraybuffer",x.onload=()=>{if(x.status==200||x.status==0&&x.response){f(x.response);return}w()},x.onerror=w,x.send(null)});var R=r.print||console.log.bind(console),C=r.printErr||console.error.bind(console);Object.assign(r,i),i=null,r.arguments&&(s=r.arguments),r.thisProgram&&(u=r.thisProgram),r.quit&&(d=r.quit);var D;r.wasmBinary&&(D=r.wasmBinary),typeof WebAssembly!="object"&&Re("no native wasm support detected");var M,N=!1,T;function K(l,f){l||Re(f)}var X,oe,ne,H,ee;function L(){var l=M.buffer;r.HEAP8=X=new Int8Array(l),r.HEAP16=ne=new Int16Array(l),r.HEAPU8=oe=new Uint8Array(l),r.HEAPU16=new Uint16Array(l),r.HEAP32=H=new Int32Array(l),r.HEAPU32=ee=new Uint32Array(l),r.HEAPF32=new Float32Array(l),r.HEAPF64=new Float64Array(l)}var Q=[],Y=[],Te=[],me=[];function _e(){if(r.preRun)for(typeof r.preRun=="function"&&(r.preRun=[r.preRun]);r.preRun.length;)se(r.preRun.shift());vr(Q)}function j(){!r.noFSInit&&!$.init.initialized&&$.init(),$.ignorePermissions=!1,vr(Y)}function ie(){vr(Te)}function re(){if(r.postRun)for(typeof r.postRun=="function"&&(r.postRun=[r.postRun]);r.postRun.length;)ht(r.postRun.shift());vr(me)}function se(l){Q.unshift(l)}function Ge(l){Y.unshift(l)}function ht(l){me.unshift(l)}var Qe=0,Ke=null;function nt(l){return l}function gt(l){Qe++,r.monitorRunDependencies&&r.monitorRunDependencies(Qe)}function He(l){if(Qe--,r.monitorRunDependencies&&r.monitorRunDependencies(Qe),Qe==0&&Ke){var f=Ke;Ke=null,f()}}function Re(l){r.onAbort&&r.onAbort(l),l="Aborted("+l+")",C(l),N=!0,T=1,l+=". Build with -sASSERTIONS for more info.";var f=new WebAssembly.RuntimeError(l);throw n(f),f}var ct="data:application/octet-stream;base64,",_t=l=>l.startsWith(ct),Fe=l=>l.startsWith("file://"),qt;qt="piper_phonemize.wasm",_t(qt)||(qt=b(qt));function ia(l){if(l==qt&&D)return new Uint8Array(D);if(z)return z(l);throw"both async and sync fetching of the wasm failed"}function sa(l){if(!D&&(c||m)){if(typeof fetch=="function"&&!Fe(l))return fetch(l,{credentials:"same-origin"}).then(f=>{if(!f.ok)throw"failed to load wasm binary file at '"+l+"'";return f.arrayBuffer()}).catch(()=>ia(l));if(I)return new Promise((f,w)=>{I(l,x=>f(new Uint8Array(x)),w)})}return Promise.resolve().then(()=>ia(l))}function Tt(l,f,w){return sa(l).then(x=>WebAssembly.instantiate(x,f)).then(x=>x).then(w,x=>{C(`failed to asynchronously prepare wasm: ${x}`),Re(x)})}function wr(l,f,w,x){return!l&&typeof WebAssembly.instantiateStreaming=="function"&&!_t(f)&&!Fe(f)&&!g&&typeof fetch=="function"?fetch(f,{credentials:"same-origin"}).then(A=>{var B=WebAssembly.instantiateStreaming(A,w);return B.then(x,function(U){return C(`wasm streaming compile failed: ${U}`),C("falling back to ArrayBuffer instantiation"),Tt(f,w,x)})}):Tt(f,w,x)}function Wa(){var l={a:Kr};function f(x,A){return Ht=x.exports,M=Ht.w,L(),Ge(Ht.x),He(),Ht}gt();function w(x){f(x.instance)}if(r.instantiateWasm)try{return r.instantiateWasm(l,f)}catch(x){C(`Module.instantiateWasm callback failed with error: ${x}`),n(x)}return wr(D,qt,l,w).catch(n),{}}var he,Ze;function oa(l){this.name="ExitStatus",this.message=`Program terminated with exit(${l})`,this.status=l}var vr=l=>{for(;l.length>0;)l.shift()(r)},Ga=r.noExitRuntime||!0,It=typeof TextDecoder<"u"?new TextDecoder("utf8"):void 0,sr=(l,f,w)=>{for(var x=f+w,A=f;l[A]&&!(A>=x);)++A;if(A-f>16&&l.buffer&&It)return It.decode(l.subarray(f,A));for(var B="";f<A;){var U=l[f++];if(!(U&128)){B+=String.fromCharCode(U);continue}var F=l[f++]&63;if((U&224)==192){B+=String.fromCharCode((U&31)<<6|F);continue}var te=l[f++]&63;if((U&240)==224?U=(U&15)<<12|F<<6|te:U=(U&7)<<18|F<<12|te<<6|l[f++]&63,U<65536)B+=String.fromCharCode(U);else{var ye=U-65536;B+=String.fromCharCode(55296|ye>>10,56320|ye&1023)}}return B},zt=(l,f)=>l?sr(oe,l,f):"",Fr=(l,f,w,x)=>{Re(`Assertion failed: ${zt(l)}, at: `+[f?zt(f):"unknown filename",w,x?zt(x):"unknown function"])};function Vn(l){this.excPtr=l,this.ptr=l-24,this.set_type=function(f){ee[this.ptr+4>>2]=f},this.get_type=function(){return ee[this.ptr+4>>2]},this.set_destructor=function(f){ee[this.ptr+8>>2]=f},this.get_destructor=function(){return ee[this.ptr+8>>2]},this.set_caught=function(f){f=f?1:0,X[this.ptr+12>>0]=f},this.get_caught=function(){return X[this.ptr+12>>0]!=0},this.set_rethrown=function(f){f=f?1:0,X[this.ptr+13>>0]=f},this.get_rethrown=function(){return X[this.ptr+13>>0]!=0},this.init=function(f,w){this.set_adjusted_ptr(0),this.set_type(f),this.set_destructor(w)},this.set_adjusted_ptr=function(f){ee[this.ptr+16>>2]=f},this.get_adjusted_ptr=function(){return ee[this.ptr+16>>2]},this.get_exception_ptr=function(){var f=dn(this.get_type());if(f)return ee[this.excPtr>>2];var w=this.get_adjusted_ptr();return w!==0?w:this.excPtr}}var Wt=0,Hn=(l,f,w)=>{var x=new Vn(l);throw x.init(f,w),Wt=l,Wt},Va=l=>(H[ln()>>2]=l,l),We={isAbs:l=>l.charAt(0)==="/",splitPath:l=>{var f=/^(\/?|)([\s\S]*?)((?:\.{1,2}|[^\/]+?|)(\.[^.\/]*|))(?:[\/]*)$/;return f.exec(l).slice(1)},normalizeArray:(l,f)=>{for(var w=0,x=l.length-1;x>=0;x--){var A=l[x];A==="."?l.splice(x,1):A===".."?(l.splice(x,1),w++):w&&(l.splice(x,1),w--)}if(f)for(;w;w--)l.unshift("..");return l},normalize:l=>{var f=We.isAbs(l),w=l.substr(-1)==="/";return l=We.normalizeArray(l.split("/").filter(x=>!!x),!f).join("/"),!l&&!f&&(l="."),l&&w&&(l+="/"),(f?"/":"")+l},dirname:l=>{var f=We.splitPath(l),w=f[0],x=f[1];return!w&&!x?".":(x&&(x=x.substr(0,x.length-1)),w+x)},basename:l=>{if(l==="/")return"/";l=We.normalize(l),l=l.replace(/\/$/,"");var f=l.lastIndexOf("/");return f===-1?l:l.substr(f+1)},join:function(){var l=Array.prototype.slice.call(arguments);return We.normalize(l.join("/"))},join2:(l,f)=>We.normalize(l+"/"+f)},ua=()=>{if(typeof crypto=="object"&&typeof crypto.getRandomValues=="function")return x=>crypto.getRandomValues(x);if(g)try{var l=Ot("crypto"),f=l.randomFillSync;if(f)return x=>l.randomFillSync(x);var w=l.randomBytes;return x=>(x.set(w(x.byteLength)),x)}catch{}Re("initRandomDevice")},qr=l=>(qr=ua())(l),Ct={resolve:function(){for(var l="",f=!1,w=arguments.length-1;w>=-1&&!f;w--){var x=w>=0?arguments[w]:$.cwd();if(typeof x!="string")throw new TypeError("Arguments to path.resolve must be strings");if(!x)return"";l=x+"/"+l,f=We.isAbs(x)}return l=We.normalizeArray(l.split("/").filter(A=>!!A),!f).join("/"),(f?"/":"")+l||"."},relative:(l,f)=>{l=Ct.resolve(l).substr(1),f=Ct.resolve(f).substr(1);function w(ye){for(var Ie=0;Ie<ye.length&&ye[Ie]==="";Ie++);for(var we=ye.length-1;we>=0&&ye[we]==="";we--);return Ie>we?[]:ye.slice(Ie,we-Ie+1)}for(var x=w(l.split("/")),A=w(f.split("/")),B=Math.min(x.length,A.length),U=B,F=0;F<B;F++)if(x[F]!==A[F]){U=F;break}for(var te=[],F=U;F<x.length;F++)te.push("..");return te=te.concat(A.slice(U)),te.join("/")}},la=[],da=l=>{for(var f=0,w=0;w<l.length;++w){var x=l.charCodeAt(w);x<=127?f++:x<=2047?f+=2:x>=55296&&x<=57343?(f+=4,++w):f+=3}return f},pa=(l,f,w,x)=>{if(!(x>0))return 0;for(var A=w,B=w+x-1,U=0;U<l.length;++U){var F=l.charCodeAt(U);if(F>=55296&&F<=57343){var te=l.charCodeAt(++U);F=65536+((F&1023)<<10)|te&1023}if(F<=127){if(w>=B)break;f[w++]=F}else if(F<=2047){if(w+1>=B)break;f[w++]=192|F>>6,f[w++]=128|F&63}else if(F<=65535){if(w+2>=B)break;f[w++]=224|F>>12,f[w++]=128|F>>6&63,f[w++]=128|F&63}else{if(w+3>=B)break;f[w++]=240|F>>18,f[w++]=128|F>>12&63,f[w++]=128|F>>6&63,f[w++]=128|F&63}}return f[w]=0,w-A};function Wr(l,f,w){var x=da(l)+1,A=new Array(x),B=pa(l,A,0,A.length);return f&&(A.length=B),A}var jn=()=>{if(!la.length){var l=null;if(g){var f=256,w=Buffer.alloc(f),x=0,A=process.stdin.fd;try{x=S.readSync(A,w)}catch(B){if(B.toString().includes("EOF"))x=0;else throw B}x>0?l=w.slice(0,x).toString("utf-8"):l=null}else typeof window<"u"&&typeof window.prompt=="function"?(l=window.prompt("Input: "),l!==null&&(l+=`
`)):typeof readline=="function"&&(l=readline(),l!==null&&(l+=`
`));if(!l)return null;la=Wr(l,!0)}return la.shift()},Gt={ttys:[],init(){},shutdown(){},register(l,f){Gt.ttys[l]={input:[],output:[],ops:f},$.registerDevice(l,Gt.stream_ops)},stream_ops:{open(l){var f=Gt.ttys[l.node.rdev];if(!f)throw new $.ErrnoError(43);l.tty=f,l.seekable=!1},close(l){l.tty.ops.fsync(l.tty)},fsync(l){l.tty.ops.fsync(l.tty)},read(l,f,w,x,A){if(!l.tty||!l.tty.ops.get_char)throw new $.ErrnoError(60);for(var B=0,U=0;U<x;U++){var F;try{F=l.tty.ops.get_char(l.tty)}catch{throw new $.ErrnoError(29)}if(F===void 0&&B===0)throw new $.ErrnoError(6);if(F==null)break;B++,f[w+U]=F}return B&&(l.node.timestamp=Date.now()),B},write(l,f,w,x,A){if(!l.tty||!l.tty.ops.put_char)throw new $.ErrnoError(60);try{for(var B=0;B<x;B++)l.tty.ops.put_char(l.tty,f[w+B])}catch{throw new $.ErrnoError(29)}return x&&(l.node.timestamp=Date.now()),B}},default_tty_ops:{get_char(l){return jn()},put_char(l,f){f===null||f===10?(R(sr(l.output,0)),l.output=[]):f!=0&&l.output.push(f)},fsync(l){l.output&&l.output.length>0&&(R(sr(l.output,0)),l.output=[])},ioctl_tcgets(l){return{c_iflag:25856,c_oflag:5,c_cflag:191,c_lflag:35387,c_cc:[3,28,127,21,4,0,1,0,17,19,26,0,18,15,23,22,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0]}},ioctl_tcsets(l,f,w){return 0},ioctl_tiocgwinsz(l){return[24,80]}},default_tty1_ops:{put_char(l,f){f===null||f===10?(C(sr(l.output,0)),l.output=[]):f!=0&&l.output.push(f)},fsync(l){l.output&&l.output.length>0&&(C(sr(l.output,0)),l.output=[])}}},ca=l=>{Re()},xe={ops_table:null,mount(l){return xe.createNode(null,"/",16895,0)},createNode(l,f,w,x){if($.isBlkdev(w)||$.isFIFO(w))throw new $.ErrnoError(63);xe.ops_table||(xe.ops_table={dir:{node:{getattr:xe.node_ops.getattr,setattr:xe.node_ops.setattr,lookup:xe.node_ops.lookup,mknod:xe.node_ops.mknod,rename:xe.node_ops.rename,unlink:xe.node_ops.unlink,rmdir:xe.node_ops.rmdir,readdir:xe.node_ops.readdir,symlink:xe.node_ops.symlink},stream:{llseek:xe.stream_ops.llseek}},file:{node:{getattr:xe.node_ops.getattr,setattr:xe.node_ops.setattr},stream:{llseek:xe.stream_ops.llseek,read:xe.stream_ops.read,write:xe.stream_ops.write,allocate:xe.stream_ops.allocate,mmap:xe.stream_ops.mmap,msync:xe.stream_ops.msync}},link:{node:{getattr:xe.node_ops.getattr,setattr:xe.node_ops.setattr,readlink:xe.node_ops.readlink},stream:{}},chrdev:{node:{getattr:xe.node_ops.getattr,setattr:xe.node_ops.setattr},stream:$.chrdev_stream_ops}});var A=$.createNode(l,f,w,x);return $.isDir(A.mode)?(A.node_ops=xe.ops_table.dir.node,A.stream_ops=xe.ops_table.dir.stream,A.contents={}):$.isFile(A.mode)?(A.node_ops=xe.ops_table.file.node,A.stream_ops=xe.ops_table.file.stream,A.usedBytes=0,A.contents=null):$.isLink(A.mode)?(A.node_ops=xe.ops_table.link.node,A.stream_ops=xe.ops_table.link.stream):$.isChrdev(A.mode)&&(A.node_ops=xe.ops_table.chrdev.node,A.stream_ops=xe.ops_table.chrdev.stream),A.timestamp=Date.now(),l&&(l.contents[f]=A,l.timestamp=A.timestamp),A},getFileDataAsTypedArray(l){return l.contents?l.contents.subarray?l.contents.subarray(0,l.usedBytes):new Uint8Array(l.contents):new Uint8Array(0)},expandFileStorage(l,f){var w=l.contents?l.contents.length:0;if(!(w>=f)){var x=1024*1024;f=Math.max(f,w*(w<x?2:1.125)>>>0),w!=0&&(f=Math.max(f,256));var A=l.contents;l.contents=new Uint8Array(f),l.usedBytes>0&&l.contents.set(A.subarray(0,l.usedBytes),0)}},resizeFileStorage(l,f){if(l.usedBytes!=f)if(f==0)l.contents=null,l.usedBytes=0;else{var w=l.contents;l.contents=new Uint8Array(f),w&&l.contents.set(w.subarray(0,Math.min(f,l.usedBytes))),l.usedBytes=f}},node_ops:{getattr(l){var f={};return f.dev=$.isChrdev(l.mode)?l.id:1,f.ino=l.id,f.mode=l.mode,f.nlink=1,f.uid=0,f.gid=0,f.rdev=l.rdev,$.isDir(l.mode)?f.size=4096:$.isFile(l.mode)?f.size=l.usedBytes:$.isLink(l.mode)?f.size=l.link.length:f.size=0,f.atime=new Date(l.timestamp),f.mtime=new Date(l.timestamp),f.ctime=new Date(l.timestamp),f.blksize=4096,f.blocks=Math.ceil(f.size/f.blksize),f},setattr(l,f){f.mode!==void 0&&(l.mode=f.mode),f.timestamp!==void 0&&(l.timestamp=f.timestamp),f.size!==void 0&&xe.resizeFileStorage(l,f.size)},lookup(l,f){throw $.genericErrors[44]},mknod(l,f,w,x){return xe.createNode(l,f,w,x)},rename(l,f,w){if($.isDir(l.mode)){var x;try{x=$.lookupNode(f,w)}catch{}if(x)for(var A in x.contents)throw new $.ErrnoError(55)}delete l.parent.contents[l.name],l.parent.timestamp=Date.now(),l.name=w,f.contents[w]=l,f.timestamp=l.parent.timestamp,l.parent=f},unlink(l,f){delete l.contents[f],l.timestamp=Date.now()},rmdir(l,f){var w=$.lookupNode(l,f);for(var x in w.contents)throw new $.ErrnoError(55);delete l.contents[f],l.timestamp=Date.now()},readdir(l){var f=[".",".."];for(var w in l.contents)l.contents.hasOwnProperty(w)&&f.push(w);return f},symlink(l,f,w){var x=xe.createNode(l,f,41471,0);return x.link=w,x},readlink(l){if(!$.isLink(l.mode))throw new $.ErrnoError(28);return l.link}},stream_ops:{read(l,f,w,x,A){var B=l.node.contents;if(A>=l.node.usedBytes)return 0;var U=Math.min(l.node.usedBytes-A,x);if(U>8&&B.subarray)f.set(B.subarray(A,A+U),w);else for(var F=0;F<U;F++)f[w+F]=B[A+F];return U},write(l,f,w,x,A,B){if(!x)return 0;var U=l.node;if(U.timestamp=Date.now(),f.subarray&&(!U.contents||U.contents.subarray)){if(B)return U.contents=f.subarray(w,w+x),U.usedBytes=x,x;if(U.usedBytes===0&&A===0)return U.contents=f.slice(w,w+x),U.usedBytes=x,x;if(A+x<=U.usedBytes)return U.contents.set(f.subarray(w,w+x),A),x}if(xe.expandFileStorage(U,A+x),U.contents.subarray&&f.subarray)U.contents.set(f.subarray(w,w+x),A);else for(var F=0;F<x;F++)U.contents[A+F]=f[w+F];return U.usedBytes=Math.max(U.usedBytes,A+x),x},llseek(l,f,w){var x=f;if(w===1?x+=l.position:w===2&&$.isFile(l.node.mode)&&(x+=l.node.usedBytes),x<0)throw new $.ErrnoError(28);return x},allocate(l,f,w){xe.expandFileStorage(l.node,f+w),l.node.usedBytes=Math.max(l.node.usedBytes,f+w)},mmap(l,f,w,x,A){if(!$.isFile(l.node.mode))throw new $.ErrnoError(43);var B,U,F=l.node.contents;if(!(A&2)&&F.buffer===X.buffer)U=!1,B=F.byteOffset;else{if((w>0||w+f<F.length)&&(F.subarray?F=F.subarray(w,w+f):F=Array.prototype.slice.call(F,w,w+f)),U=!0,B=ca(),!B)throw new $.ErrnoError(48);X.set(F,B)}return{ptr:B,allocated:U}},msync(l,f,w,x,A){return xe.stream_ops.write(l,f,0,x,w,!1),0}}},Ha=(l,f,w,x)=>{var A=`al ${l}`;I(l,B=>{K(B,`Loading data file "${l}" failed (no arrayBuffer).`),f(new Uint8Array(B)),A&&He()},B=>{if(w)w();else throw`Loading data file "${l}" failed.`}),A&&gt()},ja=(l,f,w,x,A,B)=>$.createDataFile(l,f,w,x,A,B),Ka=r.preloadPlugins||[],rt=(l,f,w,x)=>{typeof Browser<"u"&&Browser.init();var A=!1;return Ka.forEach(B=>{A||B.canHandle(f)&&(B.handle(l,f,w,x),A=!0)}),A},Za=(l,f,w,x,A,B,U,F,te,ye)=>{var Ie=f?Ct.resolve(We.join2(l,f)):l;function we(fe){function pe($e){ye&&ye(),F||ja(l,f,$e,x,A,te),B&&B(),He()}rt(fe,Ie,pe,()=>{U&&U(),He()})||pe(fe)}gt(),typeof w=="string"?Ha(w,fe=>we(fe),U):we(w)},Ya=l=>{var f={r:0,"r+":2,w:577,"w+":578,a:1089,"a+":1090},w=f[l];if(typeof w>"u")throw new Error(`Unknown file open mode: ${l}`);return w},Gr=(l,f)=>{var w=0;return l&&(w|=365),f&&(w|=146),w},$={root:null,mounts:[],devices:{},streams:[],nextInode:1,nameTable:null,currentPath:"/",initialized:!1,ignorePermissions:!0,ErrnoError:null,genericErrors:{},filesystems:null,syncFSRequests:0,lookupPath(l,f={}){if(l=Ct.resolve(l),!l)return{path:"",node:null};var w={follow_mount:!0,recurse_count:0};if(f=Object.assign(w,f),f.recurse_count>8)throw new $.ErrnoError(32);for(var x=l.split("/").filter(we=>!!we),A=$.root,B="/",U=0;U<x.length;U++){var F=U===x.length-1;if(F&&f.parent)break;if(A=$.lookupNode(A,x[U]),B=We.join2(B,x[U]),$.isMountpoint(A)&&(!F||F&&f.follow_mount)&&(A=A.mounted.root),!F||f.follow)for(var te=0;$.isLink(A.mode);){var ye=$.readlink(B);B=Ct.resolve(We.dirname(B),ye);var Ie=$.lookupPath(B,{recurse_count:f.recurse_count+1});if(A=Ie.node,te++>40)throw new $.ErrnoError(32)}}return{path:B,node:A}},getPath(l){for(var f;;){if($.isRoot(l)){var w=l.mount.mountpoint;return f?w[w.length-1]!=="/"?`${w}/${f}`:w+f:w}f=f?`${l.name}/${f}`:l.name,l=l.parent}},hashName(l,f){for(var w=0,x=0;x<f.length;x++)w=(w<<5)-w+f.charCodeAt(x)|0;return(l+w>>>0)%$.nameTable.length},hashAddNode(l){var f=$.hashName(l.parent.id,l.name);l.name_next=$.nameTable[f],$.nameTable[f]=l},hashRemoveNode(l){var f=$.hashName(l.parent.id,l.name);if($.nameTable[f]===l)$.nameTable[f]=l.name_next;else for(var w=$.nameTable[f];w;){if(w.name_next===l){w.name_next=l.name_next;break}w=w.name_next}},lookupNode(l,f){var w=$.mayLookup(l);if(w)throw new $.ErrnoError(w,l);for(var x=$.hashName(l.id,f),A=$.nameTable[x];A;A=A.name_next){var B=A.name;if(A.parent.id===l.id&&B===f)return A}return $.lookup(l,f)},createNode(l,f,w,x){var A=new $.FSNode(l,f,w,x);return $.hashAddNode(A),A},destroyNode(l){$.hashRemoveNode(l)},isRoot(l){return l===l.parent},isMountpoint(l){return!!l.mounted},isFile(l){return(l&61440)===32768},isDir(l){return(l&61440)===16384},isLink(l){return(l&61440)===40960},isChrdev(l){return(l&61440)===8192},isBlkdev(l){return(l&61440)===24576},isFIFO(l){return(l&61440)===4096},isSocket(l){return(l&49152)===49152},flagsToPermissionString(l){var f=["r","w","rw"][l&3];return l&512&&(f+="w"),f},nodePermissions(l,f){return $.ignorePermissions?0:f.includes("r")&&!(l.mode&292)||f.includes("w")&&!(l.mode&146)||f.includes("x")&&!(l.mode&73)?2:0},mayLookup(l){var f=$.nodePermissions(l,"x");return f||(l.node_ops.lookup?0:2)},mayCreate(l,f){try{var w=$.lookupNode(l,f);return 20}catch{}return $.nodePermissions(l,"wx")},mayDelete(l,f,w){var x;try{x=$.lookupNode(l,f)}catch(B){return B.errno}var A=$.nodePermissions(l,"wx");if(A)return A;if(w){if(!$.isDir(x.mode))return 54;if($.isRoot(x)||$.getPath(x)===$.cwd())return 10}else if($.isDir(x.mode))return 31;return 0},mayOpen(l,f){return l?$.isLink(l.mode)?32:$.isDir(l.mode)&&($.flagsToPermissionString(f)!=="r"||f&512)?31:$.nodePermissions(l,$.flagsToPermissionString(f)):44},MAX_OPEN_FDS:4096,nextfd(){for(var l=0;l<=$.MAX_OPEN_FDS;l++)if(!$.streams[l])return l;throw new $.ErrnoError(33)},getStreamChecked(l){var f=$.getStream(l);if(!f)throw new $.ErrnoError(8);return f},getStream:l=>$.streams[l],createStream(l,f=-1){return $.FSStream||($.FSStream=function(){this.shared={}},$.FSStream.prototype={},Object.defineProperties($.FSStream.prototype,{object:{get(){return this.node},set(w){this.node=w}},isRead:{get(){return(this.flags&2097155)!==1}},isWrite:{get(){return(this.flags&2097155)!==0}},isAppend:{get(){return this.flags&1024}},flags:{get(){return this.shared.flags},set(w){this.shared.flags=w}},position:{get(){return this.shared.position},set(w){this.shared.position=w}}})),l=Object.assign(new $.FSStream,l),f==-1&&(f=$.nextfd()),l.fd=f,$.streams[f]=l,l},closeStream(l){$.streams[l]=null},chrdev_stream_ops:{open(l){var f=$.getDevice(l.node.rdev);l.stream_ops=f.stream_ops,l.stream_ops.open&&l.stream_ops.open(l)},llseek(){throw new $.ErrnoError(70)}},major:l=>l>>8,minor:l=>l&255,makedev:(l,f)=>l<<8|f,registerDevice(l,f){$.devices[l]={stream_ops:f}},getDevice:l=>$.devices[l],getMounts(l){for(var f=[],w=[l];w.length;){var x=w.pop();f.push(x),w.push.apply(w,x.mounts)}return f},syncfs(l,f){typeof l=="function"&&(f=l,l=!1),$.syncFSRequests++,$.syncFSRequests>1&&C(`warning: ${$.syncFSRequests} FS.syncfs operations in flight at once, probably just doing extra work`);var w=$.getMounts($.root.mount),x=0;function A(U){return $.syncFSRequests--,f(U)}function B(U){if(U)return B.errored?void 0:(B.errored=!0,A(U));++x>=w.length&&A(null)}w.forEach(U=>{if(!U.type.syncfs)return B(null);U.type.syncfs(U,l,B)})},mount(l,f,w){var x=w==="/",A=!w,B;if(x&&$.root)throw new $.ErrnoError(10);if(!x&&!A){var U=$.lookupPath(w,{follow_mount:!1});if(w=U.path,B=U.node,$.isMountpoint(B))throw new $.ErrnoError(10);if(!$.isDir(B.mode))throw new $.ErrnoError(54)}var F={type:l,opts:f,mountpoint:w,mounts:[]},te=l.mount(F);return te.mount=F,F.root=te,x?$.root=te:B&&(B.mounted=F,B.mount&&B.mount.mounts.push(F)),te},unmount(l){var f=$.lookupPath(l,{follow_mount:!1});if(!$.isMountpoint(f.node))throw new $.ErrnoError(28);var w=f.node,x=w.mounted,A=$.getMounts(x);Object.keys($.nameTable).forEach(U=>{for(var F=$.nameTable[U];F;){var te=F.name_next;A.includes(F.mount)&&$.destroyNode(F),F=te}}),w.mounted=null;var B=w.mount.mounts.indexOf(x);w.mount.mounts.splice(B,1)},lookup(l,f){return l.node_ops.lookup(l,f)},mknod(l,f,w){var x=$.lookupPath(l,{parent:!0}),A=x.node,B=We.basename(l);if(!B||B==="."||B==="..")throw new $.ErrnoError(28);var U=$.mayCreate(A,B);if(U)throw new $.ErrnoError(U);if(!A.node_ops.mknod)throw new $.ErrnoError(63);return A.node_ops.mknod(A,B,f,w)},create(l,f){return f=f!==void 0?f:438,f&=4095,f|=32768,$.mknod(l,f,0)},mkdir(l,f){return f=f!==void 0?f:511,f&=1023,f|=16384,$.mknod(l,f,0)},mkdirTree(l,f){for(var w=l.split("/"),x="",A=0;A<w.length;++A)if(w[A]){x+="/"+w[A];try{$.mkdir(x,f)}catch(B){if(B.errno!=20)throw B}}},mkdev(l,f,w){return typeof w>"u"&&(w=f,f=438),f|=8192,$.mknod(l,f,w)},symlink(l,f){if(!Ct.resolve(l))throw new $.ErrnoError(44);var w=$.lookupPath(f,{parent:!0}),x=w.node;if(!x)throw new $.ErrnoError(44);var A=We.basename(f),B=$.mayCreate(x,A);if(B)throw new $.ErrnoError(B);if(!x.node_ops.symlink)throw new $.ErrnoError(63);return x.node_ops.symlink(x,A,l)},rename(l,f){var w=We.dirname(l),x=We.dirname(f),A=We.basename(l),B=We.basename(f),U,F,te;if(U=$.lookupPath(l,{parent:!0}),F=U.node,U=$.lookupPath(f,{parent:!0}),te=U.node,!F||!te)throw new $.ErrnoError(44);if(F.mount!==te.mount)throw new $.ErrnoError(75);var ye=$.lookupNode(F,A),Ie=Ct.relative(l,x);if(Ie.charAt(0)!==".")throw new $.ErrnoError(28);if(Ie=Ct.relative(f,w),Ie.charAt(0)!==".")throw new $.ErrnoError(55);var we;try{we=$.lookupNode(te,B)}catch{}if(ye!==we){var fe=$.isDir(ye.mode),pe=$.mayDelete(F,A,fe);if(pe)throw new $.ErrnoError(pe);if(pe=we?$.mayDelete(te,B,fe):$.mayCreate(te,B),pe)throw new $.ErrnoError(pe);if(!F.node_ops.rename)throw new $.ErrnoError(63);if($.isMountpoint(ye)||we&&$.isMountpoint(we))throw new $.ErrnoError(10);if(te!==F&&(pe=$.nodePermissions(F,"w"),pe))throw new $.ErrnoError(pe);$.hashRemoveNode(ye);try{F.node_ops.rename(ye,te,B)}catch($e){throw $e}finally{$.hashAddNode(ye)}}},rmdir(l){var f=$.lookupPath(l,{parent:!0}),w=f.node,x=We.basename(l),A=$.lookupNode(w,x),B=$.mayDelete(w,x,!0);if(B)throw new $.ErrnoError(B);if(!w.node_ops.rmdir)throw new $.ErrnoError(63);if($.isMountpoint(A))throw new $.ErrnoError(10);w.node_ops.rmdir(w,x),$.destroyNode(A)},readdir(l){var f=$.lookupPath(l,{follow:!0}),w=f.node;if(!w.node_ops.readdir)throw new $.ErrnoError(54);return w.node_ops.readdir(w)},unlink(l){var f=$.lookupPath(l,{parent:!0}),w=f.node;if(!w)throw new $.ErrnoError(44);var x=We.basename(l),A=$.lookupNode(w,x),B=$.mayDelete(w,x,!1);if(B)throw new $.ErrnoError(B);if(!w.node_ops.unlink)throw new $.ErrnoError(63);if($.isMountpoint(A))throw new $.ErrnoError(10);w.node_ops.unlink(w,x),$.destroyNode(A)},readlink(l){var f=$.lookupPath(l),w=f.node;if(!w)throw new $.ErrnoError(44);if(!w.node_ops.readlink)throw new $.ErrnoError(28);return Ct.resolve($.getPath(w.parent),w.node_ops.readlink(w))},stat(l,f){var w=$.lookupPath(l,{follow:!f}),x=w.node;if(!x)throw new $.ErrnoError(44);if(!x.node_ops.getattr)throw new $.ErrnoError(63);return x.node_ops.getattr(x)},lstat(l){return $.stat(l,!0)},chmod(l,f,w){var x;if(typeof l=="string"){var A=$.lookupPath(l,{follow:!w});x=A.node}else x=l;if(!x.node_ops.setattr)throw new $.ErrnoError(63);x.node_ops.setattr(x,{mode:f&4095|x.mode&-4096,timestamp:Date.now()})},lchmod(l,f){$.chmod(l,f,!0)},fchmod(l,f){var w=$.getStreamChecked(l);$.chmod(w.node,f)},chown(l,f,w,x){var A;if(typeof l=="string"){var B=$.lookupPath(l,{follow:!x});A=B.node}else A=l;if(!A.node_ops.setattr)throw new $.ErrnoError(63);A.node_ops.setattr(A,{timestamp:Date.now()})},lchown(l,f,w){$.chown(l,f,w,!0)},fchown(l,f,w){var x=$.getStreamChecked(l);$.chown(x.node,f,w)},truncate(l,f){if(f<0)throw new $.ErrnoError(28);var w;if(typeof l=="string"){var x=$.lookupPath(l,{follow:!0});w=x.node}else w=l;if(!w.node_ops.setattr)throw new $.ErrnoError(63);if($.isDir(w.mode))throw new $.ErrnoError(31);if(!$.isFile(w.mode))throw new $.ErrnoError(28);var A=$.nodePermissions(w,"w");if(A)throw new $.ErrnoError(A);w.node_ops.setattr(w,{size:f,timestamp:Date.now()})},ftruncate(l,f){var w=$.getStreamChecked(l);if((w.flags&2097155)===0)throw new $.ErrnoError(28);$.truncate(w.node,f)},utime(l,f,w){var x=$.lookupPath(l,{follow:!0}),A=x.node;A.node_ops.setattr(A,{timestamp:Math.max(f,w)})},open(l,f,w){if(l==="")throw new $.ErrnoError(44);f=typeof f=="string"?Ya(f):f,w=typeof w>"u"?438:w,f&64?w=w&4095|32768:w=0;var x;if(typeof l=="object")x=l;else{l=We.normalize(l);try{var A=$.lookupPath(l,{follow:!(f&131072)});x=A.node}catch{}}var B=!1;if(f&64)if(x){if(f&128)throw new $.ErrnoError(20)}else x=$.mknod(l,w,0),B=!0;if(!x)throw new $.ErrnoError(44);if($.isChrdev(x.mode)&&(f&=-513),f&65536&&!$.isDir(x.mode))throw new $.ErrnoError(54);if(!B){var U=$.mayOpen(x,f);if(U)throw new $.ErrnoError(U)}f&512&&!B&&$.truncate(x,0),f&=-131713;var F=$.createStream({node:x,path:$.getPath(x),flags:f,seekable:!0,position:0,stream_ops:x.stream_ops,ungotten:[],error:!1});return F.stream_ops.open&&F.stream_ops.open(F),r.logReadFiles&&!(f&1)&&($.readFiles||($.readFiles={}),l in $.readFiles||($.readFiles[l]=1)),F},close(l){if($.isClosed(l))throw new $.ErrnoError(8);l.getdents&&(l.getdents=null);try{l.stream_ops.close&&l.stream_ops.close(l)}catch(f){throw f}finally{$.closeStream(l.fd)}l.fd=null},isClosed(l){return l.fd===null},llseek(l,f,w){if($.isClosed(l))throw new $.ErrnoError(8);if(!l.seekable||!l.stream_ops.llseek)throw new $.ErrnoError(70);if(w!=0&&w!=1&&w!=2)throw new $.ErrnoError(28);return l.position=l.stream_ops.llseek(l,f,w),l.ungotten=[],l.position},read(l,f,w,x,A){if(x<0||A<0)throw new $.ErrnoError(28);if($.isClosed(l))throw new $.ErrnoError(8);if((l.flags&2097155)===1)throw new $.ErrnoError(8);if($.isDir(l.node.mode))throw new $.ErrnoError(31);if(!l.stream_ops.read)throw new $.ErrnoError(28);var B=typeof A<"u";if(!B)A=l.position;else if(!l.seekable)throw new $.ErrnoError(70);var U=l.stream_ops.read(l,f,w,x,A);return B||(l.position+=U),U},write(l,f,w,x,A,B){if(x<0||A<0)throw new $.ErrnoError(28);if($.isClosed(l))throw new $.ErrnoError(8);if((l.flags&2097155)===0)throw new $.ErrnoError(8);if($.isDir(l.node.mode))throw new $.ErrnoError(31);if(!l.stream_ops.write)throw new $.ErrnoError(28);l.seekable&&l.flags&1024&&$.llseek(l,0,2);var U=typeof A<"u";if(!U)A=l.position;else if(!l.seekable)throw new $.ErrnoError(70);var F=l.stream_ops.write(l,f,w,x,A,B);return U||(l.position+=F),F},allocate(l,f,w){if($.isClosed(l))throw new $.ErrnoError(8);if(f<0||w<=0)throw new $.ErrnoError(28);if((l.flags&2097155)===0)throw new $.ErrnoError(8);if(!$.isFile(l.node.mode)&&!$.isDir(l.node.mode))throw new $.ErrnoError(43);if(!l.stream_ops.allocate)throw new $.ErrnoError(138);l.stream_ops.allocate(l,f,w)},mmap(l,f,w,x,A){if((x&2)!==0&&(A&2)===0&&(l.flags&2097155)!==2)throw new $.ErrnoError(2);if((l.flags&2097155)===1)throw new $.ErrnoError(2);if(!l.stream_ops.mmap)throw new $.ErrnoError(43);return l.stream_ops.mmap(l,f,w,x,A)},msync(l,f,w,x,A){return l.stream_ops.msync?l.stream_ops.msync(l,f,w,x,A):0},munmap:l=>0,ioctl(l,f,w){if(!l.stream_ops.ioctl)throw new $.ErrnoError(59);return l.stream_ops.ioctl(l,f,w)},readFile(l,f={}){if(f.flags=f.flags||0,f.encoding=f.encoding||"binary",f.encoding!=="utf8"&&f.encoding!=="binary")throw new Error(`Invalid encoding type "${f.encoding}"`);var w,x=$.open(l,f.flags),A=$.stat(l),B=A.size,U=new Uint8Array(B);return $.read(x,U,0,B,0),f.encoding==="utf8"?w=sr(U,0):f.encoding==="binary"&&(w=U),$.close(x),w},writeFile(l,f,w={}){w.flags=w.flags||577;var x=$.open(l,w.flags,w.mode);if(typeof f=="string"){var A=new Uint8Array(da(f)+1),B=pa(f,A,0,A.length);$.write(x,A,0,B,void 0,w.canOwn)}else if(ArrayBuffer.isView(f))$.write(x,f,0,f.byteLength,void 0,w.canOwn);else throw new Error("Unsupported data type");$.close(x)},cwd:()=>$.currentPath,chdir(l){var f=$.lookupPath(l,{follow:!0});if(f.node===null)throw new $.ErrnoError(44);if(!$.isDir(f.node.mode))throw new $.ErrnoError(54);var w=$.nodePermissions(f.node,"x");if(w)throw new $.ErrnoError(w);$.currentPath=f.path},createDefaultDirectories(){$.mkdir("/tmp"),$.mkdir("/home"),$.mkdir("/home/web_user")},createDefaultDevices(){$.mkdir("/dev"),$.registerDevice($.makedev(1,3),{read:()=>0,write:(x,A,B,U,F)=>U}),$.mkdev("/dev/null",$.makedev(1,3)),Gt.register($.makedev(5,0),Gt.default_tty_ops),Gt.register($.makedev(6,0),Gt.default_tty1_ops),$.mkdev("/dev/tty",$.makedev(5,0)),$.mkdev("/dev/tty1",$.makedev(6,0));var l=new Uint8Array(1024),f=0,w=()=>(f===0&&(f=qr(l).byteLength),l[--f]);$.createDevice("/dev","random",w),$.createDevice("/dev","urandom",w),$.mkdir("/dev/shm"),$.mkdir("/dev/shm/tmp")},createSpecialDirectories(){$.mkdir("/proc");var l=$.mkdir("/proc/self");$.mkdir("/proc/self/fd"),$.mount({mount(){var f=$.createNode(l,"fd",16895,73);return f.node_ops={lookup(w,x){var A=+x,B=$.getStreamChecked(A),U={parent:null,mount:{mountpoint:"fake"},node_ops:{readlink:()=>B.path}};return U.parent=U,U}},f}},{},"/proc/self/fd")},createStandardStreams(){r.stdin?$.createDevice("/dev","stdin",r.stdin):$.symlink("/dev/tty","/dev/stdin"),r.stdout?$.createDevice("/dev","stdout",null,r.stdout):$.symlink("/dev/tty","/dev/stdout"),r.stderr?$.createDevice("/dev","stderr",null,r.stderr):$.symlink("/dev/tty1","/dev/stderr"),$.open("/dev/stdin",0),$.open("/dev/stdout",1),$.open("/dev/stderr",1)},ensureErrnoError(){$.ErrnoError||($.ErrnoError=function(f,w){this.name="ErrnoError",this.node=w,this.setErrno=function(x){this.errno=x},this.setErrno(f),this.message="FS error"},$.ErrnoError.prototype=new Error,$.ErrnoError.prototype.constructor=$.ErrnoError,[44].forEach(l=>{$.genericErrors[l]=new $.ErrnoError(l),$.genericErrors[l].stack="<generic error, no stack>"}))},staticInit(){$.ensureErrnoError(),$.nameTable=new Array(4096),$.mount(xe,{},"/"),$.createDefaultDirectories(),$.createDefaultDevices(),$.createSpecialDirectories(),$.filesystems={MEMFS:xe}},init(l,f,w){$.init.initialized=!0,$.ensureErrnoError(),r.stdin=l||r.stdin,r.stdout=f||r.stdout,r.stderr=w||r.stderr,$.createStandardStreams()},quit(){$.init.initialized=!1;for(var l=0;l<$.streams.length;l++){var f=$.streams[l];f&&$.close(f)}},findObject(l,f){var w=$.analyzePath(l,f);return w.exists?w.object:null},analyzePath(l,f){try{var w=$.lookupPath(l,{follow:!f});l=w.path}catch{}var x={isRoot:!1,exists:!1,error:0,name:null,path:null,object:null,parentExists:!1,parentPath:null,parentObject:null};try{var w=$.lookupPath(l,{parent:!0});x.parentExists=!0,x.parentPath=w.path,x.parentObject=w.node,x.name=We.basename(l),w=$.lookupPath(l,{follow:!f}),x.exists=!0,x.path=w.path,x.object=w.node,x.name=w.node.name,x.isRoot=w.path==="/"}catch(A){x.error=A.errno}return x},createPath(l,f,w,x){l=typeof l=="string"?l:$.getPath(l);for(var A=f.split("/").reverse();A.length;){var B=A.pop();if(B){var U=We.join2(l,B);try{$.mkdir(U)}catch{}l=U}}return U},createFile(l,f,w,x,A){var B=We.join2(typeof l=="string"?l:$.getPath(l),f),U=Gr(x,A);return $.create(B,U)},createDataFile(l,f,w,x,A,B){var U=f;l&&(l=typeof l=="string"?l:$.getPath(l),U=f?We.join2(l,f):l);var F=Gr(x,A),te=$.create(U,F);if(w){if(typeof w=="string"){for(var ye=new Array(w.length),Ie=0,we=w.length;Ie<we;++Ie)ye[Ie]=w.charCodeAt(Ie);w=ye}$.chmod(te,F|146);var fe=$.open(te,577);$.write(fe,w,0,w.length,0,B),$.close(fe),$.chmod(te,F)}return te},createDevice(l,f,w,x){var A=We.join2(typeof l=="string"?l:$.getPath(l),f),B=Gr(!!w,!!x);$.createDevice.major||($.createDevice.major=64);var U=$.makedev($.createDevice.major++,0);return $.registerDevice(U,{open(F){F.seekable=!1},close(F){x&&x.buffer&&x.buffer.length&&x(10)},read(F,te,ye,Ie,we){for(var fe=0,pe=0;pe<Ie;pe++){var $e;try{$e=w()}catch{throw new $.ErrnoError(29)}if($e===void 0&&fe===0)throw new $.ErrnoError(6);if($e==null)break;fe++,te[ye+pe]=$e}return fe&&(F.node.timestamp=Date.now()),fe},write(F,te,ye,Ie,we){for(var fe=0;fe<Ie;fe++)try{x(te[ye+fe])}catch{throw new $.ErrnoError(29)}return Ie&&(F.node.timestamp=Date.now()),fe}}),$.mkdev(A,B,U)},forceLoadFile(l){if(l.isDevice||l.isFolder||l.link||l.contents)return!0;if(typeof XMLHttpRequest<"u")throw new Error("Lazy loading should have been performed (contents set) in createLazyFile, but it was not. Lazy loading only works in web workers. Use --embed-file or --preload-file in emcc on the main thread.");if(v)try{l.contents=Wr(v(l.url),!0),l.usedBytes=l.contents.length}catch{throw new $.ErrnoError(29)}else throw new Error("Cannot load without read() or XMLHttpRequest.")},createLazyFile(l,f,w,x,A){function B(){this.lengthKnown=!1,this.chunks=[]}if(B.prototype.get=function(pe){if(!(pe>this.length-1||pe<0)){var $e=pe%this.chunkSize,Oe=pe/this.chunkSize|0;return this.getter(Oe)[$e]}},B.prototype.setDataGetter=function(pe){this.getter=pe},B.prototype.cacheLength=function(){var pe=new XMLHttpRequest;if(pe.open("HEAD",w,!1),pe.send(null),!(pe.status>=200&&pe.status<300||pe.status===304))throw new Error("Couldn't load "+w+". Status: "+pe.status);var $e=Number(pe.getResponseHeader("Content-length")),Oe,ze=(Oe=pe.getResponseHeader("Accept-Ranges"))&&Oe==="bytes",Be=(Oe=pe.getResponseHeader("Content-Encoding"))&&Oe==="gzip",V=1024*1024;ze||(V=$e);var le=(Ve,lt)=>{if(Ve>lt)throw new Error("invalid range ("+Ve+", "+lt+") or no bytes requested!");if(lt>$e-1)throw new Error("only "+$e+" bytes available! programmer error!");var Je=new XMLHttpRequest;if(Je.open("GET",w,!1),$e!==V&&Je.setRequestHeader("Range","bytes="+Ve+"-"+lt),Je.responseType="arraybuffer",Je.overrideMimeType&&Je.overrideMimeType("text/plain; charset=x-user-defined"),Je.send(null),!(Je.status>=200&&Je.status<300||Je.status===304))throw new Error("Couldn't load "+w+". Status: "+Je.status);return Je.response!==void 0?new Uint8Array(Je.response||[]):Wr(Je.responseText||"",!0)},at=this;at.setDataGetter(Ve=>{var lt=Ve*V,Je=(Ve+1)*V-1;if(Je=Math.min(Je,$e-1),typeof at.chunks[Ve]>"u"&&(at.chunks[Ve]=le(lt,Je)),typeof at.chunks[Ve]>"u")throw new Error("doXHR failed!");return at.chunks[Ve]}),(Be||!$e)&&(V=$e=1,$e=this.getter(0).length,V=$e,R("LazyFiles on gzip forces download of the whole file when length is accessed")),this._length=$e,this._chunkSize=V,this.lengthKnown=!0},typeof XMLHttpRequest<"u"){if(!m)throw"Cannot do synchronous binary XHRs outside webworkers in modern browsers. Use --embed-file or --preload-file in emcc";var U=new B;Object.defineProperties(U,{length:{get:function(){return this.lengthKnown||this.cacheLength(),this._length}},chunkSize:{get:function(){return this.lengthKnown||this.cacheLength(),this._chunkSize}}});var F={isDevice:!1,contents:U}}else var F={isDevice:!1,url:w};var te=$.createFile(l,f,F,x,A);F.contents?te.contents=F.contents:F.url&&(te.contents=null,te.url=F.url),Object.defineProperties(te,{usedBytes:{get:function(){return this.contents.length}}});var ye={},Ie=Object.keys(te.stream_ops);Ie.forEach(fe=>{var pe=te.stream_ops[fe];ye[fe]=function(){return $.forceLoadFile(te),pe.apply(null,arguments)}});function we(fe,pe,$e,Oe,ze){var Be=fe.node.contents;if(ze>=Be.length)return 0;var V=Math.min(Be.length-ze,Oe);if(Be.slice)for(var le=0;le<V;le++)pe[$e+le]=Be[ze+le];else for(var le=0;le<V;le++)pe[$e+le]=Be.get(ze+le);return V}return ye.read=(fe,pe,$e,Oe,ze)=>($.forceLoadFile(te),we(fe,pe,$e,Oe,ze)),ye.mmap=(fe,pe,$e,Oe,ze)=>{$.forceLoadFile(te);var Be=ca();if(!Be)throw new $.ErrnoError(48);return we(fe,X,Be,pe,$e),{ptr:Be,allocated:!0}},te.stream_ops=ye,te}},qe={DEFAULT_POLLMASK:5,calculateAt(l,f,w){if(We.isAbs(f))return f;var x;if(l===-100)x=$.cwd();else{var A=qe.getStreamFromFD(l);x=A.path}if(f.length==0){if(!w)throw new $.ErrnoError(44);return x}return We.join2(x,f)},doStat(l,f,w){try{var x=l(f)}catch(F){if(F&&F.node&&We.normalize(f)!==We.normalize($.getPath(F.node)))return-54;throw F}H[w>>2]=x.dev,H[w+4>>2]=x.mode,ee[w+8>>2]=x.nlink,H[w+12>>2]=x.uid,H[w+16>>2]=x.gid,H[w+20>>2]=x.rdev,Ze=[x.size>>>0,(he=x.size,+Math.abs(he)>=1?he>0?+Math.floor(he/4294967296)>>>0:~~+Math.ceil((he-+(~~he>>>0))/4294967296)>>>0:0)],H[w+24>>2]=Ze[0],H[w+28>>2]=Ze[1],H[w+32>>2]=4096,H[w+36>>2]=x.blocks;var A=x.atime.getTime(),B=x.mtime.getTime(),U=x.ctime.getTime();return Ze=[Math.floor(A/1e3)>>>0,(he=Math.floor(A/1e3),+Math.abs(he)>=1?he>0?+Math.floor(he/4294967296)>>>0:~~+Math.ceil((he-+(~~he>>>0))/4294967296)>>>0:0)],H[w+40>>2]=Ze[0],H[w+44>>2]=Ze[1],ee[w+48>>2]=A%1e3*1e3,Ze=[Math.floor(B/1e3)>>>0,(he=Math.floor(B/1e3),+Math.abs(he)>=1?he>0?+Math.floor(he/4294967296)>>>0:~~+Math.ceil((he-+(~~he>>>0))/4294967296)>>>0:0)],H[w+56>>2]=Ze[0],H[w+60>>2]=Ze[1],ee[w+64>>2]=B%1e3*1e3,Ze=[Math.floor(U/1e3)>>>0,(he=Math.floor(U/1e3),+Math.abs(he)>=1?he>0?+Math.floor(he/4294967296)>>>0:~~+Math.ceil((he-+(~~he>>>0))/4294967296)>>>0:0)],H[w+72>>2]=Ze[0],H[w+76>>2]=Ze[1],ee[w+80>>2]=U%1e3*1e3,Ze=[x.ino>>>0,(he=x.ino,+Math.abs(he)>=1?he>0?+Math.floor(he/4294967296)>>>0:~~+Math.ceil((he-+(~~he>>>0))/4294967296)>>>0:0)],H[w+88>>2]=Ze[0],H[w+92>>2]=Ze[1],0},doMsync(l,f,w,x,A){if(!$.isFile(f.node.mode))throw new $.ErrnoError(43);if(x&2)return 0;var B=oe.slice(l,l+w);$.msync(f,B,A,w,x)},varargs:void 0,get(){var l=H[+qe.varargs>>2];return qe.varargs+=4,l},getp(){return qe.get()},getStr(l){var f=zt(l);return f},getStreamFromFD(l){var f=$.getStreamChecked(l);return f}};function Xa(l,f,w){qe.varargs=w;try{var x=qe.getStreamFromFD(l);switch(f){case 0:{var A=qe.get();if(A<0)return-28;for(;$.streams[A];)A++;var B;return B=$.createStream(x,A),B.fd}case 1:case 2:return 0;case 3:return x.flags;case 4:{var A=qe.get();return x.flags|=A,0}case 5:{var A=qe.getp(),U=0;return ne[A+U>>1]=2,0}case 6:case 7:return 0;case 16:case 8:return-28;case 9:return Va(28),-1;default:return-28}}catch(F){if(typeof $>"u"||F.name!=="ErrnoError")throw F;return-F.errno}}var fa=(l,f,w)=>pa(l,oe,f,w);function Qa(l,f,w){try{var x=qe.getStreamFromFD(l);x.getdents||(x.getdents=$.readdir(x.path));for(var A=280,B=0,U=$.llseek(x,0,1),F=Math.floor(U/A);F<x.getdents.length&&B+A<=w;){var te,ye,Ie=x.getdents[F];if(Ie===".")te=x.node.id,ye=4;else if(Ie===".."){var we=$.lookupPath(x.path,{parent:!0});te=we.node.id,ye=4}else{var fe=$.lookupNode(x.node,Ie);te=fe.id,ye=$.isChrdev(fe.mode)?2:$.isDir(fe.mode)?4:$.isLink(fe.mode)?10:8}Ze=[te>>>0,(he=te,+Math.abs(he)>=1?he>0?+Math.floor(he/4294967296)>>>0:~~+Math.ceil((he-+(~~he>>>0))/4294967296)>>>0:0)],H[f+B>>2]=Ze[0],H[f+B+4>>2]=Ze[1],Ze=[(F+1)*A>>>0,(he=(F+1)*A,+Math.abs(he)>=1?he>0?+Math.floor(he/4294967296)>>>0:~~+Math.ceil((he-+(~~he>>>0))/4294967296)>>>0:0)],H[f+B+8>>2]=Ze[0],H[f+B+12>>2]=Ze[1],ne[f+B+16>>1]=280,X[f+B+18>>0]=ye,fa(Ie,f+B+19,256),B+=A,F+=1}return $.llseek(x,F*A,0),B}catch(pe){if(typeof $>"u"||pe.name!=="ErrnoError")throw pe;return-pe.errno}}function Ja(l,f,w){qe.varargs=w;try{var x=qe.getStreamFromFD(l);switch(f){case 21509:return x.tty?0:-59;case 21505:{if(!x.tty)return-59;if(x.tty.ops.ioctl_tcgets){var A=x.tty.ops.ioctl_tcgets(x),B=qe.getp();H[B>>2]=A.c_iflag||0,H[B+4>>2]=A.c_oflag||0,H[B+8>>2]=A.c_cflag||0,H[B+12>>2]=A.c_lflag||0;for(var U=0;U<32;U++)X[B+U+17>>0]=A.c_cc[U]||0;return 0}return 0}case 21510:case 21511:case 21512:return x.tty?0:-59;case 21506:case 21507:case 21508:{if(!x.tty)return-59;if(x.tty.ops.ioctl_tcsets){for(var B=qe.getp(),F=H[B>>2],te=H[B+4>>2],ye=H[B+8>>2],Ie=H[B+12>>2],we=[],U=0;U<32;U++)we.push(X[B+U+17>>0]);return x.tty.ops.ioctl_tcsets(x.tty,f,{c_iflag:F,c_oflag:te,c_cflag:ye,c_lflag:Ie,c_cc:we})}return 0}case 21519:{if(!x.tty)return-59;var B=qe.getp();return H[B>>2]=0,0}case 21520:return x.tty?-28:-59;case 21531:{var B=qe.getp();return $.ioctl(x,f,B)}case 21523:{if(!x.tty)return-59;if(x.tty.ops.ioctl_tiocgwinsz){var fe=x.tty.ops.ioctl_tiocgwinsz(x.tty),B=qe.getp();ne[B>>1]=fe[0],ne[B+2>>1]=fe[1]}return 0}case 21524:return x.tty?0:-59;case 21515:return x.tty?0:-59;default:return-28}}catch(pe){if(typeof $>"u"||pe.name!=="ErrnoError")throw pe;return-pe.errno}}function en(l,f,w,x){qe.varargs=x;try{f=qe.getStr(f),f=qe.calculateAt(l,f);var A=x?qe.get():0;return $.open(f,w,A).fd}catch(B){if(typeof $>"u"||B.name!=="ErrnoError")throw B;return-B.errno}}function tn(l){try{return l=qe.getStr(l),$.rmdir(l),0}catch(f){if(typeof $>"u"||f.name!=="ErrnoError")throw f;return-f.errno}}function rn(l,f){try{return l=qe.getStr(l),qe.doStat($.stat,l,f)}catch(w){if(typeof $>"u"||w.name!=="ErrnoError")throw w;return-w.errno}}function an(l,f,w){try{return f=qe.getStr(f),f=qe.calculateAt(l,f),w===0?$.unlink(f):w===512?$.rmdir(f):Re("Invalid flags passed to unlinkat"),0}catch(x){if(typeof $>"u"||x.name!=="ErrnoError")throw x;return-x.errno}}var Kn=!0,St=()=>Kn,ma=()=>{Re("")},ha=()=>Date.now(),Zn=(l,f,w)=>oe.copyWithin(l,f,f+w),or=l=>{Re("OOM")},At=l=>{oe.length,or()},Vr={},Yn=()=>u||"./this.program",br=()=>{if(!br.strings){var l=(typeof navigator=="object"&&navigator.languages&&navigator.languages[0]||"C").replace("-","_")+".UTF-8",f={USER:"web_user",LOGNAME:"web_user",PATH:"/",PWD:"/",HOME:"/home/web_user",LANG:l,_:Yn()};for(var w in Vr)Vr[w]===void 0?delete f[w]:f[w]=Vr[w];var x=[];for(var w in f)x.push(`${w}=${f[w]}`);br.strings=x}return br.strings},nn=(l,f)=>{for(var w=0;w<l.length;++w)X[f++>>0]=l.charCodeAt(w);X[f>>0]=0},Yt=(l,f)=>{var w=0;return br().forEach((x,A)=>{var B=f+w;ee[l+A*4>>2]=B,nn(x,B),w+=x.length+1}),0},ga=(l,f)=>{var w=br();ee[l>>2]=w.length;var x=0;return w.forEach(A=>x+=A.length+1),ee[f>>2]=x,0},ft=0,yt=()=>Ga||ft>0,_a=l=>{T=l,yt()||(r.onExit&&r.onExit(l),N=!0),d(l,new oa(l))},sn=(l,f)=>{T=l,_a(l)},Xn=sn;function Qn(l){try{var f=qe.getStreamFromFD(l);return $.close(f),0}catch(w){if(typeof $>"u"||w.name!=="ErrnoError")throw w;return w.errno}}var Jn=(l,f,w,x)=>{for(var A=0,B=0;B<w;B++){var U=ee[f>>2],F=ee[f+4>>2];f+=8;var te=$.read(l,X,U,F,x);if(te<0)return-1;if(A+=te,te<F)break}return A};function ei(l,f,w,x){try{var A=qe.getStreamFromFD(l),B=Jn(A,f,w);return ee[x>>2]=B,0}catch(U){if(typeof $>"u"||U.name!=="ErrnoError")throw U;return U.errno}}var ti=(l,f)=>f+2097152>>>0<4194305-!!l?(l>>>0)+f*4294967296:NaN;function Vt(l,f,w,x,A){var B=ti(f,w);try{if(isNaN(B))return 61;var U=qe.getStreamFromFD(l);return $.llseek(U,B,x),Ze=[U.position>>>0,(he=U.position,+Math.abs(he)>=1?he>0?+Math.floor(he/4294967296)>>>0:~~+Math.ceil((he-+(~~he>>>0))/4294967296)>>>0:0)],H[A>>2]=Ze[0],H[A+4>>2]=Ze[1],U.getdents&&B===0&&x===0&&(U.getdents=null),0}catch(F){if(typeof $>"u"||F.name!=="ErrnoError")throw F;return F.errno}}var Hr=(l,f,w,x)=>{for(var A=0,B=0;B<w;B++){var U=ee[f>>2],F=ee[f+4>>2];f+=8;var te=$.write(l,X,U,F,x);if(te<0)return-1;A+=te}return A};function ri(l,f,w,x){try{var A=qe.getStreamFromFD(l),B=Hr(A,f,w);return ee[x>>2]=B,0}catch(U){if(typeof $>"u"||U.name!=="ErrnoError")throw U;return U.errno}}var $r=l=>l%4===0&&(l%100!==0||l%400===0),ai=(l,f)=>{for(var w=0,x=0;x<=f;w+=l[x++]);return w},on=[31,29,31,30,31,30,31,31,30,31,30,31],un=[31,28,31,30,31,30,31,31,30,31,30,31],ni=(l,f)=>{for(var w=new Date(l.getTime());f>0;){var x=$r(w.getFullYear()),A=w.getMonth(),B=(x?on:un)[A];if(f>B-w.getDate())f-=B-w.getDate()+1,w.setDate(1),A<11?w.setMonth(A+1):(w.setMonth(0),w.setFullYear(w.getFullYear()+1));else return w.setDate(w.getDate()+f),w}return w},ii=(l,f)=>{X.set(l,f)},si=(l,f,w,x)=>{var A=ee[x+40>>2],B={tm_sec:H[x>>2],tm_min:H[x+4>>2],tm_hour:H[x+8>>2],tm_mday:H[x+12>>2],tm_mon:H[x+16>>2],tm_year:H[x+20>>2],tm_wday:H[x+24>>2],tm_yday:H[x+28>>2],tm_isdst:H[x+32>>2],tm_gmtoff:H[x+36>>2],tm_zone:A?zt(A):""},U=zt(w),F={"%c":"%a %b %d %H:%M:%S %Y","%D":"%m/%d/%y","%F":"%Y-%m-%d","%h":"%b","%r":"%I:%M:%S %p","%R":"%H:%M","%T":"%H:%M:%S","%x":"%m/%d/%y","%X":"%H:%M:%S","%Ec":"%c","%EC":"%C","%Ex":"%m/%d/%y","%EX":"%H:%M:%S","%Ey":"%y","%EY":"%Y","%Od":"%d","%Oe":"%e","%OH":"%H","%OI":"%I","%Om":"%m","%OM":"%M","%OS":"%S","%Ou":"%u","%OU":"%U","%OV":"%V","%Ow":"%w","%OW":"%W","%Oy":"%y"};for(var te in F)U=U.replace(new RegExp(te,"g"),F[te]);var ye=["Sunday","Monday","Tuesday","Wednesday","Thursday","Friday","Saturday"],Ie=["January","February","March","April","May","June","July","August","September","October","November","December"];function we(V,le,at){for(var Ve=typeof V=="number"?V.toString():V||"";Ve.length<le;)Ve=at[0]+Ve;return Ve}function fe(V,le){return we(V,le,"0")}function pe(V,le){function at(lt){return lt<0?-1:lt>0?1:0}var Ve;return(Ve=at(V.getFullYear()-le.getFullYear()))===0&&(Ve=at(V.getMonth()-le.getMonth()))===0&&(Ve=at(V.getDate()-le.getDate())),Ve}function $e(V){switch(V.getDay()){case 0:return new Date(V.getFullYear()-1,11,29);case 1:return V;case 2:return new Date(V.getFullYear(),0,3);case 3:return new Date(V.getFullYear(),0,2);case 4:return new Date(V.getFullYear(),0,1);case 5:return new Date(V.getFullYear()-1,11,31);case 6:return new Date(V.getFullYear()-1,11,30)}}function Oe(V){var le=ni(new Date(V.tm_year+1900,0,1),V.tm_yday),at=new Date(le.getFullYear(),0,4),Ve=new Date(le.getFullYear()+1,0,4),lt=$e(at),Je=$e(Ve);return pe(lt,le)<=0?pe(Je,le)<=0?le.getFullYear()+1:le.getFullYear():le.getFullYear()-1}var ze={"%a":V=>ye[V.tm_wday].substring(0,3),"%A":V=>ye[V.tm_wday],"%b":V=>Ie[V.tm_mon].substring(0,3),"%B":V=>Ie[V.tm_mon],"%C":V=>{var le=V.tm_year+1900;return fe(le/100|0,2)},"%d":V=>fe(V.tm_mday,2),"%e":V=>we(V.tm_mday,2," "),"%g":V=>Oe(V).toString().substring(2),"%G":V=>Oe(V),"%H":V=>fe(V.tm_hour,2),"%I":V=>{var le=V.tm_hour;return le==0?le=12:le>12&&(le-=12),fe(le,2)},"%j":V=>fe(V.tm_mday+ai($r(V.tm_year+1900)?on:un,V.tm_mon-1),3),"%m":V=>fe(V.tm_mon+1,2),"%M":V=>fe(V.tm_min,2),"%n":()=>`
`,"%p":V=>V.tm_hour>=0&&V.tm_hour<12?"AM":"PM","%S":V=>fe(V.tm_sec,2),"%t":()=>"	","%u":V=>V.tm_wday||7,"%U":V=>{var le=V.tm_yday+7-V.tm_wday;return fe(Math.floor(le/7),2)},"%V":V=>{var le=Math.floor((V.tm_yday+7-(V.tm_wday+6)%7)/7);if((V.tm_wday+371-V.tm_yday-2)%7<=2&&le++,le){if(le==53){var Ve=(V.tm_wday+371-V.tm_yday)%7;Ve!=4&&(Ve!=3||!$r(V.tm_year))&&(le=1)}}else{le=52;var at=(V.tm_wday+7-V.tm_yday-1)%7;(at==4||at==5&&$r(V.tm_year%400-1))&&le++}return fe(le,2)},"%w":V=>V.tm_wday,"%W":V=>{var le=V.tm_yday+7-(V.tm_wday+6)%7;return fe(Math.floor(le/7),2)},"%y":V=>(V.tm_year+1900).toString().substring(2),"%Y":V=>V.tm_year+1900,"%z":V=>{var le=V.tm_gmtoff,at=le>=0;return le=Math.abs(le)/60,le=le/60*100+le%60,(at?"+":"-")+("0000"+le).slice(-4)},"%Z":V=>V.tm_zone,"%%":()=>"%"};U=U.replace(/%%/g,"\0\0");for(var te in ze)U.includes(te)&&(U=U.replace(new RegExp(te,"g"),ze[te](B)));U=U.replace(/\0\0/g,"%");var Be=Wr(U,!1);return Be.length>f?0:(ii(Be,l),Be.length-1)},oi=(l,f,w,x,A)=>si(l,f,w,x),ui=l=>{if(l instanceof oa||l=="unwind")return T;d(1,l)},li=l=>{var f=da(l)+1,w=ya(f);return fa(l,w,f),w},xr=function(l,f,w,x){l||(l=this),this.parent=l,this.mount=l.mount,this.mounted=null,this.id=$.nextInode++,this.name=f,this.mode=w,this.node_ops={},this.stream_ops={},this.rdev=x},jr=365,ur=146;Object.defineProperties(xr.prototype,{read:{get:function(){return(this.mode&jr)===jr},set:function(l){l?this.mode|=jr:this.mode&=~jr}},write:{get:function(){return(this.mode&ur)===ur},set:function(l){l?this.mode|=ur:this.mode&=~ur}},isFolder:{get:function(){return $.isDir(this.mode)}},isDevice:{get:function(){return $.isChrdev(this.mode)}}}),$.FSNode=xr,$.createPreloadedFile=Za,$.staticInit(),r.FS_createPath=$.createPath,r.FS_createDataFile=$.createDataFile,r.FS_createPreloadedFile=$.createPreloadedFile,r.FS_unlink=$.unlink,r.FS_createLazyFile=$.createLazyFile,r.FS_createDevice=$.createDevice;var Kr={a:Fr,b:Hn,e:Xa,r:Qa,v:Ja,f:en,p:tn,o:rn,q:an,j:St,h:ma,g:ha,k:Zn,n:At,s:Yt,t:ga,d:Xn,c:Qn,u:ei,l:Vt,i:ri,m:oi},Ht=Wa(),Zr=r._main=(l,f)=>(Zr=r._main=Ht.y)(l,f),ln=()=>(ln=Ht.z)(),ya=l=>(ya=Ht.B)(l),dn=l=>(dn=Ht.C)(l);r.addRunDependency=gt,r.removeRunDependency=He,r.FS_createPath=$.createPath,r.FS_createLazyFile=$.createLazyFile,r.FS_createDevice=$.createDevice,r.callMain=kr,r.FS_createPreloadedFile=$.createPreloadedFile,r.FS=$,r.FS_createDataFile=$.createDataFile,r.FS_unlink=$.unlink;var Yr;Ke=function l(){Yr||pn(),Yr||(Ke=l)};function kr(l=[]){var f=Zr;l.unshift(u);var w=l.length,x=ya((w+1)*4),A=x;l.forEach(U=>{ee[A>>2]=li(U),A+=4}),ee[A>>2]=0;try{var B=f(w,x);return sn(B,!0),B}catch(U){return ui(U)}}function pn(l=s){if(Qe>0||(_e(),Qe>0))return;function f(){Yr||(Yr=!0,r.calledRun=!0,!N&&(j(),ie(),a(r),r.onRuntimeInitialized&&r.onRuntimeInitialized(),Rt&&kr(l),re()))}r.setStatus?(r.setStatus("Running..."),setTimeout(function(){setTimeout(function(){r.setStatus("")},1),f()},1)):f()}if(r.preInit)for(typeof r.preInit=="function"&&(r.preInit=[r.preInit]);r.preInit.length>0;)r.preInit.pop()();var Rt=!1;return r.noInitialRun&&(Rt=!1),pn(),t.ready}})()});var Eg={};Hu(Eg,{InferenceSession:()=>Gs,LoraAdapter:()=>Vs,TRACE:()=>Pa,TRACE_EVENT_BEGIN:()=>fr,TRACE_EVENT_END:()=>mr,TRACE_FUNC_BEGIN:()=>$t,TRACE_FUNC_END:()=>mt,Tensor:()=>Ft,default:()=>$1,env:()=>Xe,registerBackend:()=>Br});async function Yu(e={}){var t=e,r=!!globalThis.window,a=!!globalThis.WorkerGlobalScope,n=a&&self.name?.startsWith("em-pthread");t.mountExternalData=(o,p)=>{o.startsWith("./")&&(o=o.substring(2)),(t.jd||(t.jd=new Map)).set(o,p)},t.unmountExternalData=()=>{delete t.jd,delete t.ke,delete t.je,delete t.le},globalThis.SharedArrayBuffer??new WebAssembly.Memory({initial:0,maximum:0,shared:!0}).buffer.constructor;let i=o=>async(...p)=>{try{if(t.hd)throw Error("Session already started");let _=t.hd={Vd:p[0],errors:[]},h=await o(...p);if(t.hd!==_)throw Error("Session mismatch");t.pd?.flush();let E=_.errors;if(0<E.length){let O=await Promise.all(E);if(O=O.filter(P=>P),0<O.length)throw Error(O.join(`
`))}return h}finally{t.hd=null}};t.jsepInit=(o,p)=>{if(o==="webgpu"){[t.pd,t.Ld,t.Pd,t.rd,t.Od,t.ic,t.Qd,t.Sd,t.Md,t.Nd,t.Rd]=p;let _=t.pd;t.jsepRegisterBuffer=(h,E,O,P)=>_.registerBuffer(h,E,O,P),t.jsepGetBuffer=h=>_.getBuffer(h),t.jsepCreateDownloader=(h,E,O)=>_.createDownloader(h,E,O),t.jsepOnCreateSession=h=>{_.onCreateSession(h)},t.jsepOnReleaseSession=h=>{_.onReleaseSession(h)},t.jsepOnRunStart=h=>_.onRunStart(h),t.Td=(h,E)=>{_.upload(h,E)}}else if(o==="webnn"){let _=p[0];[t.ce,t.Cd,t.webnnEnsureTensor,t.Dd,t.webnnDownloadTensor,t.be,t.webnnEnableTraceEvent]=p.slice(1),t.webnnReleaseTensorId=t.Cd,t.webnnUploadTensor=t.Dd,t.webnnRegisterMLContext=t.be,t.webnnOnRunStart=h=>_.onRunStart(h),t.webnnOnRunEnd=_.onRunEnd.bind(_),t.webnnOnReleaseSession=h=>{_.onReleaseSession(h)},t.webnnCreateMLTensorDownloader=(h,E)=>_.createMLTensorDownloader(h,E),t.webnnRegisterMLTensor=(h,E,O,P)=>_.registerMLTensor(h,E,O,P),t.webnnCreateMLContext=h=>_.createMLContext(h),t.webnnRegisterGraphInput=_.registerGraphInput.bind(_),t.webnnIsGraphInput=_.isGraphInput.bind(_),t.webnnRegisterGraphOutput=_.registerGraphOutput.bind(_),t.webnnIsGraphOutput=_.isGraphOutput.bind(_),t.webnnCreateTemporaryTensor=_.createTemporaryTensor.bind(_),t.webnnIsGraphInputOutputTypeSupported=_.isGraphInputOutputTypeSupported.bind(_)}};let s=()=>{let o=p=>(..._)=>{let h=l;return _=p(..._),l!=h?new Promise((E,O)=>{F={resolve:E,reject:O}}):_};(p=>{for(let _ of p)t[_]=o(t[_])})("_OrtAppendExecutionProvider _OrtAppendExecutionProviderV2 _OrtCreateSession _OrtRun _OrtRunWithBinding _OrtBindInput".split(" ")),i!==void 0&&(t._OrtRun=i(t._OrtRun),t._OrtRunWithBinding=i(t._OrtRunWithBinding)),s=void 0};t.asyncInit=()=>{s?.()};var u,d,c=(o,p)=>{throw p},m=Lt.url,g="";if(r||a){try{g=new URL(".",m).href}catch{}a&&(d=o=>{var p=new XMLHttpRequest;return p.open("GET",o,!1),p.responseType="arraybuffer",p.send(null),new Uint8Array(p.response)}),u=async o=>{if(N(o))return new Promise((_,h)=>{var E=new XMLHttpRequest;E.open("GET",o,!0),E.responseType="arraybuffer",E.onload=()=>{E.status==200||E.status==0&&E.response?_(E.response):h(E.status)},E.onerror=h,E.send(null)});var p=await fetch(o,{credentials:"same-origin"});if(p.ok)return p.arrayBuffer();throw Error(p.status+" : "+p.url)}}var y,b,v,I,z,S,k=console.log.bind(console),R=console.error.bind(console),C=k,D=R,M=!1,N=o=>o.startsWith("file://");function T(){It.buffer!=oe.buffer&&re()}if(n){let o=function(p){try{var _=p.data,h=_.bd;if(h==="load"){let E=[];self.onmessage=O=>E.push(O),S=()=>{postMessage({bd:"loaded"});for(let O of E)o(O);self.onmessage=o};for(let O of _.Hd)t[O]&&!t[O].proxy||(t[O]=(...P)=>{postMessage({bd:"callHandler",Fd:O,args:P})},O=="print"&&(C=t[O]),O=="printErr"&&(D=t[O]));It=_.Zd,re(),b=_.$d,Qe(),hn()}else if(h==="run"){(function(E){var O=(T(),Q)[E+52>>>2>>>0];E=(T(),Q)[E+56>>>2>>>0],Qo(O,O-E),Se(O)})(_.ad),fi(_.ad,0,0,1,0,0),oa(),ur(_.ad),X||(Ho(),X=!0);try{sr(_.Xd,_.nd)}catch(E){if(E!="unwind")throw E}}else _.target!=="setimmediate"&&(h==="checkMailbox"?X&&Kr():h&&(D(`worker: received unknown command ${h}`),D(_)))}catch(E){throw jo(),E}};var K=o,X=!1;self.onunhandledrejection=p=>{throw p.reason||p},self.onmessage=o}var oe,ne,H,ee,L,Q,Y,Te,me,_e,j,ie=!1;function re(){var o=It.buffer;t.HEAP8=oe=new Int8Array(o),H=new Int16Array(o),t.HEAPU8=ne=new Uint8Array(o),ee=new Uint16Array(o),t.HEAP32=L=new Int32Array(o),t.HEAPU32=Q=new Uint32Array(o),Y=new Float32Array(o),Te=new Float64Array(o),me=new BigInt64Array(o),_e=new BigUint64Array(o)}function se(){ie=!0,n?S():Xt.vb()}function Ge(o){throw D(o="Aborted("+o+")"),M=!0,o=new WebAssembly.RuntimeError(o+". Build with -sASSERTIONS for more info."),z?.(o),o}function ht(){return{a:{na:p0,jb:d0,g:Vn,G:Hn,f:Ct,o:la,h:da,$:pa,b:Wr,S:jn,Ja:ca,n:xe,aa:Za,_a:Ya,Fa:Gr,Ha:$,$a:qe,Ya:Xa,Ra:fa,Xa:Qa,la:Ja,Ga:en,Da:tn,Za:rn,Ea:an,eb:Kn,ga:Yn,ya:br,wa:Xn,fa:Jn,N:ei,I:ti,xa:ri,_:oi,za:ui,Ua:li,Ba:Ht,Ka:ln,ua:ya,ha:dn,Ta:ur,bb:Yr,Q:Ie,r:Be,c:ga,kb:V,y:le,M:at,D:Ve,m:lt,s:Je,lb:Mg,J:Ng,R:Pg,j:Ug,u:Lg,q:Fg,k:qg,Oa:Wg,Pa:Gg,Qa:Vg,Ma:Ro,Na:Oo,va:Do,gb:jg,db:Yg,v:Xg,ba:Qg,ia:Jg,cb:Kg,V:e0,ab:t0,Ca:r0,F:Hg,U:a0,ma:fn,Aa:i0,ib:n0,hb:s0,Va:Po,Wa:Uo,Ia:sa,T:Lo,La:Fo,ka:qo,Sa:Wo,ja:Go,nb:Z0,oa:G0,ob:K0,pa:W0,H:R0,e:h0,t:f0,w:c0,B:E0,pb:L0,Z:U0,x:w0,qa:F0,X:V0,ca:P0,qb:N0,ea:_0,O:T0,sb:D0,ra:M0,tb:O0,L:C0,Y:q0,d:m0,A:y0,l:g0,mb:Y0,p:b0,z:$0,C:v0,E:x0,K:I0,sa:A0,P:H0,da:z0,W:j0,ub:S0,ta:k0,rb:B0,i:u0,a:It,fb:qt}}}async function Qe(){function o(h,E){var O=Xt=h.exports;h={};for(let[P,W]of Object.entries(O))typeof W=="function"?(O=pn(W),h[P]=O):h[P]=W;return Xt=h,Xt=(function(){var P=Xt,W=ae=>ke=>ae(ke)>>>0,J=ae=>()=>ae()>>>0;return(P=Object.assign({},P)).wb=W(P.wb),P.ec=J(P.ec),P.gc=W(P.gc),P.uc=W(P.uc),P.vc=J(P.vc),P.zc=W(P.zc),P})(),Wa.push(Xt.hc),Vo=(h=Xt).wb,Ho=h.xb,t._OrtInit=h.yb,t._OrtGetLastError=h.zb,t._OrtCreateSessionOptions=h.Ab,t._OrtAppendExecutionProvider=h.Bb,t._OrtGetEpDevices=h.Cb,t._OrtEpDevice_EpName=h.Db,t._OrtAppendExecutionProviderV2=h.Eb,t._OrtAddFreeDimensionOverride=h.Fb,t._OrtAddSessionConfigEntry=h.Gb,t._OrtReleaseSessionOptions=h.Hb,t._OrtCreateSession=h.Ib,t._OrtReleaseSession=h.Jb,t._OrtGetInputOutputCount=h.Kb,t._OrtGetInputOutputMetadata=h.Lb,t._OrtFree=h.Mb,t._OrtCreateTensor=h.Nb,t._OrtGetTensorData=h.Ob,t._OrtReleaseTensor=h.Pb,t._OrtCreateLoraAdapter=h.Qb,t._OrtReleaseLoraAdapter=h.Rb,t._OrtCreateRunOptions=h.Sb,t._OrtAddRunConfigEntry=h.Tb,t._OrtRunOptionsAddActiveLoraAdapter=h.Ub,t._OrtReleaseRunOptions=h.Vb,t._OrtCreateBinding=h.Wb,t._OrtBindInput=h.Xb,t._OrtBindOutput=h.Yb,t._OrtClearBoundOutputs=h.Zb,t._OrtReleaseBinding=h._b,t._OrtRunWithBinding=h.$b,t._OrtRun=h.ac,t._OrtEndProfiling=h.bc,t._JsepOutput=h.cc,t._JsepGetNodeName=h.dc,mn=h.ec,jt=t._free=h.fc,va=t._malloc=h.gc,fi=h.jc,jo=h.kc,Ko=h.lc,Zo=h.mc,mi=h.nc,Yo=h.oc,Xo=h.pc,Ce=h.qc,ba=h.rc,Qo=h.sc,Se=h.tc,hi=h.uc,Ee=h.vc,Jo=h.wc,gi=h.xc,eu=h.yc,tu=h.zc,ru=h.Ac,_i=h.Bc,au=h.Cc,nu=h.Dc,iu=h.Ec,su=h.Fc,ou=h.Gc,uu=h.Hc,lu=h.Ic,du=h.Jc,pu=h.Kc,cu=h.Lc,fu=h.Mc,mu=h.Nc,hu=h.Oc,gu=h.Pc,_u=h.Qc,yu=h.Rc,wu=h.Sc,vu=h.Tc,bu=h.Uc,$u=h.Vc,xu=h.Wc,ku=h.Xc,Su=h.Yc,Eu=h._c,Tu=h.$c,Iu=h.kd,zu=h.ld,Cu=h.qd,Au=h.vd,Ru=h.wd,Ou=h.xd,Du=h.yd,Bu=h.zd,Mu=h.Ad,Nu=h.Bd,Pu=h.Gd,Uu=h.Jd,Lu=h.fe,Fu=h.ge,qu=h.he,Wu=h.ie,b=E,Xt}var p,_=ht();return t.instantiateWasm?new Promise(h=>{t.instantiateWasm(_,(E,O)=>{h(o(E,O))})}):n?o(new WebAssembly.Instance(b,ht()),b):(j??(j=t.locateFile?t.locateFile?t.locateFile("ort-wasm-simd-threaded.jsep.wasm",g):g+"ort-wasm-simd-threaded.jsep.wasm":new URL("ort-wasm-simd-threaded.jsep.wasm",Lt.url).href),p=await(async function(h){var E=j;if(!y&&!N(E))try{var O=fetch(E,{credentials:"same-origin"});return await WebAssembly.instantiateStreaming(O,h)}catch(P){D(`wasm streaming compile failed: ${P}`),D("falling back to ArrayBuffer instantiation")}return(async function(P,W){try{var J=await(async function(ae){if(!y)try{var ke=await u(ae);return new Uint8Array(ke)}catch{}if(ae==j&&y)ae=new Uint8Array(y);else{if(!d)throw"both async and sync fetching of the wasm failed";ae=d(ae)}return ae})(P);return await WebAssembly.instantiate(J,W)}catch(ae){D(`failed to asynchronously prepare wasm: ${ae}`),Ge(ae)}})(E,h)})(_),o(p.instance,p.module))}class Ke{constructor(p){ju(this,"name","ExitStatus");this.message=`Program terminated with exit(${p})`,this.status=p}}var nt=o=>{o.terminate(),o.onmessage=()=>{}},gt=[],He=0,Re=null,ct=o=>{Tt.length==0&&(Ga(),vr(Tt[0]));var p=Tt.pop();if(!p)return 6;wr.push(p),he[o.ad]=p,p.ad=o.ad;var _={bd:"run",Xd:o.Wd,nd:o.nd,ad:o.ad};return p.postMessage(_,o.ud),0},_t=0,Fe=(o,p,..._)=>{var h,E=16*_.length,O=Ee(),P=hi(E),W=P>>>3;for(h of _)typeof h=="bigint"?((T(),me)[W++>>>0]=1n,(T(),me)[W++>>>0]=h):((T(),me)[W++>>>0]=0n,(T(),Te)[W++>>>0]=h);return o=Ko(o,0,E,P,p),Se(O),o};function qt(o){if(n)return Fe(0,1,o);if(v=o,!(0<_t)){for(var p of wr)nt(p);for(p of Tt)nt(p);Tt=[],wr=[],he={},M=!0}c(0,new Ke(o))}function ia(o){if(n)return Fe(1,0,o);sa(o)}var sa=o=>{if(v=o,n)throw ia(o),"unwind";qt(o)},Tt=[],wr=[],Wa=[],he={},Ze=o=>{var p=o.ad;delete he[p],Tt.push(o),wr.splice(wr.indexOf(o),1),o.ad=0,Zo(p)};function oa(){Wa.forEach(o=>o())}var vr=o=>new Promise(p=>{o.onmessage=E=>{var O=E.data;if(E=O.bd,O.md&&O.md!=mn()){var P=he[O.md];P?P.postMessage(O,O.ud):D(`Internal error! Worker sent a message "${E}" to target pthread ${O.md}, but that thread no longer exists!`)}else E==="checkMailbox"?Kr():E==="spawnThread"?ct(O):E==="cleanupThread"?xr(()=>{Ze(he[O.Yd])}):E==="loaded"?(o.loaded=!0,p(o)):O.target==="setimmediate"?o.postMessage(O):E==="uncaughtException"?o.onerror(O.error):E==="callHandler"?t[O.Fd](...O.args):E&&D(`worker sent an unknown command ${E}`)},o.onerror=E=>{throw D(`worker sent an error! ${E.filename}:${E.lineno}: ${E.message}`),E};var _,h=[];for(_ of[])t.propertyIsEnumerable(_)&&h.push(_);o.postMessage({bd:"load",Hd:h,Zd:It,$d:b})});function Ga(){var o=new Worker((()=>{let p=URL;return Lt.url>"file:"&&Lt.url<"file;"?new p("ort.bundle.min.mjs",Lt.url):new URL(Lt.url)})(),{type:"module",workerData:"em-pthread",name:"em-pthread"});Tt.push(o)}var It,sr=(o,p)=>{_t=0,o=_i(o,p),0<_t?v=o:mi(o)},zt=[],Fr=0;function Vn(o){var p=new ua(o>>>=0);return(T(),oe)[p.cd+12>>>0]==0&&(Va(p,!0),Fr--),We(p,!1),zt.push(p),tu(o)}var Wt=0,Hn=()=>{Ce(0,0);var o=zt.pop();Jo(o.od),Wt=0};function Va(o,p){p=p?1:0,(T(),oe)[o.cd+12>>>0]=p}function We(o,p){p=p?1:0,(T(),oe)[o.cd+13>>>0]=p}class ua{constructor(p){this.od=p,this.cd=p-24}}var qr=o=>{var p=Wt;if(!p)return ba(0),0;var _=new ua(p);(T(),Q)[_.cd+16>>>2>>>0]=p;var h=(T(),Q)[_.cd+4>>>2>>>0];if(!h)return ba(0),p;for(var E of o){if(E===0||E===h)break;if(eu(E,h,_.cd+16))return ba(E),p}return ba(h),p};function Ct(){return qr([])}function la(o){return qr([o>>>0])}function da(o,p,_,h){return qr([o>>>0,p>>>0,_>>>0,h>>>0])}var pa=()=>{var o=zt.pop();o||Ge("no exception to throw");var p=o.od;throw(T(),oe)[o.cd+13>>>0]==0&&(zt.push(o),We(o,!0),Va(o,!1),Fr++),gi(p),Wt=p};function Wr(o,p,_){var h=new ua(o>>>=0);throw p>>>=0,_>>>=0,(T(),Q)[h.cd+16>>>2>>>0]=0,(T(),Q)[h.cd+4>>>2>>>0]=p,(T(),Q)[h.cd+8>>>2>>>0]=_,gi(o),Fr++,Wt=o}var jn=()=>Fr;function Gt(o,p,_,h){return n?Fe(2,1,o,p,_,h):ca(o,p,_,h)}function ca(o,p,_,h){if(o>>>=0,p>>>=0,_>>>=0,h>>>=0,!globalThis.SharedArrayBuffer)return 6;var E=[];return n&&E.length===0?Gt(o,p,_,h):(o={Wd:_,ad:o,nd:h,ud:E},n?(o.bd="spawnThread",postMessage(o,E),0):ct(o))}function xe(o){throw Wt||(Wt=o>>>0),Wt}var Ha=globalThis.TextDecoder&&new TextDecoder,ja=(o,p,_,h)=>{if(_=p+_,h)return _;for(;o[p]&&!(p>=_);)++p;return p},Ka=(o,p=0,_,h)=>{if(16<(_=ja(o,p>>>=0,_,h))-p&&o.buffer&&Ha)return Ha.decode(o.buffer instanceof ArrayBuffer?o.subarray(p,_):o.slice(p,_));for(h="";p<_;){var E=o[p++];if(128&E){var O=63&o[p++];if((224&E)==192)h+=String.fromCharCode((31&E)<<6|O);else{var P=63&o[p++];65536>(E=(240&E)==224?(15&E)<<12|O<<6|P:(7&E)<<18|O<<12|P<<6|63&o[p++])?h+=String.fromCharCode(E):(E-=65536,h+=String.fromCharCode(55296|E>>10,56320|1023&E))}}else h+=String.fromCharCode(E)}return h},rt=(o,p,_)=>(o>>>=0)?Ka((T(),ne),o,p,_):"";function Za(o,p,_){return n?Fe(3,1,o,p,_):0}function Ya(o,p){if(n)return Fe(4,1,o,p)}function Gr(o,p){if(n)return Fe(5,1,o,p)}function $(o,p,_){if(n)return Fe(6,1,o,p,_)}function qe(o,p,_){return n?Fe(7,1,o,p,_):0}function Xa(o,p){if(n)return Fe(8,1,o,p)}function fa(o,p,_){if(n)return Fe(9,1,o,p,_)}function Qa(o,p,_,h){if(n)return Fe(10,1,o,p,_,h)}function Ja(o,p,_,h){if(n)return Fe(11,1,o,p,_,h)}function en(o,p,_,h){if(n)return Fe(12,1,o,p,_,h)}function tn(o){if(n)return Fe(13,1,o)}function rn(o,p){if(n)return Fe(14,1,o,p)}function an(o,p,_){if(n)return Fe(15,1,o,p,_)}var Kn=()=>Ge(""),St=o=>{o>>>=0;for(var p="";;){var _=(T(),ne)[o++>>>0];if(!_)return p;p+=String.fromCharCode(_)}},ma={},ha={},Zn={},or=class extends Error{constructor(o){super(o),this.name="BindingError"}};function At(o,p,_={}){return(function(h,E,O={}){var P=E.name;if(!h)throw new or(`type "${P}" must have a positive integer typeid pointer`);if(ha.hasOwnProperty(h)){if(O.Id)return;throw new or(`Cannot register type '${P}' twice`)}ha[h]=E,delete Zn[h],ma.hasOwnProperty(h)&&(E=ma[h],delete ma[h],E.forEach(W=>W()))})(o,p,_)}var Vr=(o,p,_)=>{switch(p){case 1:return _?h=>(T(),oe)[h>>>0]:h=>(T(),ne)[h>>>0];case 2:return _?h=>(T(),H)[h>>>1>>>0]:h=>(T(),ee)[h>>>1>>>0];case 4:return _?h=>(T(),L)[h>>>2>>>0]:h=>(T(),Q)[h>>>2>>>0];case 8:return _?h=>(T(),me)[h>>>3>>>0]:h=>(T(),_e)[h>>>3>>>0];default:throw new TypeError(`invalid integer width (${p}): ${o}`)}};function Yn(o,p,_,h,E){o>>>=0,_>>>=0,p=St(p>>>0);let O=P=>P;if(h=h===0n){let P=8*_;O=W=>BigInt.asUintN(P,W),E=O(E)}At(o,{name:p,Zc:O,ed:(P,W)=>(typeof W=="number"&&(W=BigInt(W)),W),dd:Vr(p,_,!h),gd:null})}function br(o,p,_,h){At(o>>>=0,{name:p=St(p>>>0),Zc:function(E){return!!E},ed:function(E,O){return O?_:h},dd:function(E){return this.Zc((T(),ne)[E>>>0])},gd:null})}var nn=[],Yt=[0,1,,1,null,1,!0,1,!1,1];function ga(o){9<(o>>>=0)&&--Yt[o+1]===0&&(Yt[o]=void 0,nn.push(o))}var ft=o=>{if(!o)throw new or(`Cannot use deleted val. handle = ${o}`);return Yt[o]},yt=o=>{switch(o){case void 0:return 2;case null:return 4;case!0:return 6;case!1:return 8;default:let p=nn.pop()||Yt.length;return Yt[p]=o,Yt[p+1]=1,p}};function _a(o){return this.Zc((T(),Q)[o>>>2>>>0])}var sn={name:"emscripten::val",Zc:o=>{var p=ft(o);return ga(o),p},ed:(o,p)=>yt(p),dd:_a,gd:null};function Xn(o){return At(o>>>0,sn)}var Qn=(o,p)=>{switch(p){case 4:return function(_){return this.Zc((T(),Y)[_>>>2>>>0])};case 8:return function(_){return this.Zc((T(),Te)[_>>>3>>>0])};default:throw new TypeError(`invalid float width (${p}): ${o}`)}};function Jn(o,p,_){_>>>=0,At(o>>>=0,{name:p=St(p>>>0),Zc:h=>h,ed:(h,E)=>E,dd:Qn(p,_),gd:null})}function ei(o,p,_,h,E){o>>>=0,_>>>=0,p=St(p>>>0);let O=W=>W;if(h===0){var P=32-8*_;O=W=>W<<P>>>P,E=O(E)}At(o,{name:p,Zc:O,ed:(W,J)=>J,dd:Vr(p,_,h!==0),gd:null})}function ti(o,p,_){function h(O){var P=(T(),Q)[O>>>2>>>0];return O=(T(),Q)[O+4>>>2>>>0],new E((T(),oe).buffer,O,P)}var E=[Int8Array,Uint8Array,Int16Array,Uint16Array,Int32Array,Uint32Array,Float32Array,Float64Array,BigInt64Array,BigUint64Array][p];At(o>>>=0,{name:_=St(_>>>0),Zc:h,dd:h},{Id:!0})}var Vt=(o,p,_)=>{var h=(T(),ne);if(p>>>=0,0<_){var E=p;_=p+_-1;for(var O=0;O<o.length;++O){var P=o.codePointAt(O);if(127>=P){if(p>=_)break;h[p++>>>0]=P}else if(2047>=P){if(p+1>=_)break;h[p++>>>0]=192|P>>6,h[p++>>>0]=128|63&P}else if(65535>=P){if(p+2>=_)break;h[p++>>>0]=224|P>>12,h[p++>>>0]=128|P>>6&63,h[p++>>>0]=128|63&P}else{if(p+3>=_)break;h[p++>>>0]=240|P>>18,h[p++>>>0]=128|P>>12&63,h[p++>>>0]=128|P>>6&63,h[p++>>>0]=128|63&P,O++}}h[p>>>0]=0,o=p-E}else o=0;return o},Hr=o=>{for(var p=0,_=0;_<o.length;++_){var h=o.charCodeAt(_);127>=h?p++:2047>=h?p+=2:55296<=h&&57343>=h?(p+=4,++_):p+=3}return p};function ri(o,p){At(o>>>=0,{name:p=St(p>>>0),Zc(_){var h=(T(),Q)[_>>>2>>>0];return h=rt(_+4,h,!0),jt(_),h},ed(_,h){h instanceof ArrayBuffer&&(h=new Uint8Array(h));var E=typeof h=="string";if(!(E||ArrayBuffer.isView(h)&&h.BYTES_PER_ELEMENT==1))throw new or("Cannot pass non-string to std::string");var O=E?Hr(h):h.length,P=va(4+O+1),W=P+4;return(T(),Q)[P>>>2>>>0]=O,E?Vt(h,W,O+1):(T(),ne).set(h,W>>>0),_!==null&&_.push(jt,P),P},dd:_a,gd(_){jt(_)}})}var $r=globalThis.TextDecoder?new TextDecoder("utf-16le"):void 0,ai=(o,p,_)=>{if(o>>>=1,16<(p=ja((T(),ee),o,p/2,_))-o&&$r)return $r.decode((T(),ee).slice(o,p));for(_="";o<p;++o){var h=(T(),ee)[o>>>0];_+=String.fromCharCode(h)}return _},on=(o,p,_)=>{if(_??(_=2147483647),2>_)return 0;var h=p;_=(_-=2)<2*o.length?_/2:o.length;for(var E=0;E<_;++E){var O=o.charCodeAt(E);(T(),H)[p>>>1>>>0]=O,p+=2}return(T(),H)[p>>>1>>>0]=0,p-h},un=o=>2*o.length,ni=(o,p,_)=>{var h="";o>>>=2;for(var E=0;!(E>=p/4);E++){var O=(T(),Q)[o+E>>>0];if(!O&&!_)break;h+=String.fromCodePoint(O)}return h},ii=(o,p,_)=>{if(p>>>=0,_??(_=2147483647),4>_)return 0;var h=p;_=h+_-4;for(var E=0;E<o.length;++E){var O=o.codePointAt(E);if(65535<O&&E++,(T(),L)[p>>>2>>>0]=O,(p+=4)+4>_)break}return(T(),L)[p>>>2>>>0]=0,p-h},si=o=>{for(var p=0,_=0;_<o.length;++_)65535<o.codePointAt(_)&&_++,p+=4;return p};function oi(o,p,_){if(o>>>=0,p>>>=0,_=St(_>>>=0),p===2)var h=ai,E=on,O=un;else h=ni,E=ii,O=si;At(o,{name:_,Zc:P=>{var W=(T(),Q)[P>>>2>>>0];return W=h(P+4,W*p,!0),jt(P),W},ed:(P,W)=>{if(typeof W!="string")throw new or(`Cannot pass non-string to C++ string type ${_}`);var J=O(W),ae=va(4+J+p);return(T(),Q)[ae>>>2>>>0]=J/p,E(W,ae+4,J+p),P!==null&&P.push(jt,ae),ae},dd:_a,gd(P){jt(P)}})}function ui(o,p){At(o>>>=0,{Kd:!0,name:p=St(p>>>0),Zc:()=>{},ed:()=>{}})}function li(o){fi(o>>>0,!a,1,!r,131072,!1),oa()}var xr=o=>{if(!M)try{if(o(),!(0<_t))try{n?mn()&&mi(v):sa(v)}catch(p){p instanceof Ke||p=="unwind"||c(0,p)}}catch(p){p instanceof Ke||p=="unwind"||c(0,p)}},jr=!Atomics.waitAsync||globalThis.navigator?.userAgent&&91>Number((navigator.userAgent.match(/Chrom(e|ium)\/([0-9]+)\./)||[])[2]);function ur(o){o>>>=0,jr||(Atomics.waitAsync((T(),L),o>>>2,o).value.then(Kr),o+=128,Atomics.store((T(),L),o>>>2,1))}var Kr=()=>xr(()=>{var o=mn();o&&(ur(o),Xo())});function Ht(o,p){(o>>>=0)==p>>>0?setTimeout(Kr):n?postMessage({md:o,bd:"checkMailbox"}):(o=he[o])&&o.postMessage({bd:"checkMailbox"})}var Zr=[];function ln(o,p,_,h,E){for(p>>>=0,E>>>=0,Zr.length=0,_=E>>>3,h=E+h>>>3;_<h;){var O;O=(T(),me)[_++>>>0]?(T(),me)[_++>>>0]:(T(),Te)[_++>>>0],Zr.push(O)}return(p?yi[p]:l0[o])(...Zr)}var ya=()=>{_t=0};function dn(o){o>>>=0,n?postMessage({bd:"cleanupThread",Yd:o}):Ze(he[o])}function Yr(o){}var kr=o=>{try{o()}catch(p){Ge(p)}};function pn(o){var p=(..._)=>{w.push(o);try{return o(..._)}finally{M||(w.pop(),l&&Rt===1&&w.length===0&&(Rt=0,_t+=1,kr(Fu),typeof Fibers<"u"&&Fibers.ne()))}};return B.set(o,p),p}var Rt=0,l=null,f=0,w=[],x=new Map,A=new Map,B=new Map,U=0,F=null,te=[],ye=o=>(function(p){if(!M){if(Rt===0){var _=!1,h=!1;p((E=0)=>{if(!M&&(f=E,_=!0,h)){Rt=2,kr(()=>qu(l)),typeof MainLoop<"u"&&MainLoop.Ed&&MainLoop.resume(),E=!1;try{var O=(function(){var J=(T(),L)[l+8>>>2>>>0];return J=A.get(J),J=B.get(J),--_t,J()})()}catch(J){O=J,E=!0}var P=!1;if(!l){var W=F;W&&(F=null,(E?W.reject:W.resolve)(O),P=!0)}if(E&&!P)throw O}}),h=!0,_||(Rt=1,l=(function(){var E=va(65548),O=E+12;if((T(),Q)[E>>>2>>>0]=O,(T(),Q)[E+4>>>2>>>0]=O+65536,O=w[0],!x.has(O)){var P=U++;x.set(O,P),A.set(P,O)}return O=x.get(O),(T(),L)[E+8>>>2>>>0]=O,E})(),typeof MainLoop<"u"&&MainLoop.Ed&&MainLoop.pause(),kr(()=>Lu(l)))}else Rt===2?(Rt=0,kr(Wu),jt(l),l=null,te.forEach(xr)):Ge(`invalid state: ${Rt}`);return f}})(p=>{o().then(p)});function Ie(o){return o>>>=0,ye(async()=>{var p=await ft(o);return yt(p)})}var we=[],fe=o=>{var p=we.length;return we.push(o),p},pe=(o,p)=>{for(var _=Array(o),h=0;h<o;++h){var E=h,O=(T(),Q)[p+4*h>>>2>>>0],P=ha[O];if(P===void 0)throw o=`parameter ${h}`,O=Vo(O),p=St(O),jt(O),new or(`${o} has unknown type ${p}`);_[E]=P}return _},$e=(o,p,_)=>{var h=[];return o=o(h,_),h.length&&((T(),Q)[p>>>2>>>0]=yt(h)),o},Oe={},ze=o=>{var p=Oe[o];return p===void 0?St(o):p};function Be(o,p,_){var[h,...E]=pe(o,p>>>0);p=h.ed.bind(h);var O=E.map(J=>J.dd.bind(J));o--;var P={toValue:ft};switch(o=O.map((J,ae)=>{var ke=`argFromPtr${ae}`;return P[ke]=J,`${ke}(args${ae?"+"+8*ae:""})`}),_){case 0:var W="toValue(handle)";break;case 2:W="new (toValue(handle))";break;case 3:W="";break;case 1:P.getStringOrSymbol=ze,W="toValue(handle)[getStringOrSymbol(methodName)]"}return W+=`(${o})`,h.Kd||(P.toReturnWire=p,P.emval_returnValue=$e,W=`return emval_returnValue(toReturnWire, destructorsRef, ${W})`),W=`return function (handle, methodName, destructorsRef, args) {
  ${W}
  }`,_=new Function(Object.keys(P),W)(...Object.values(P)),W=`methodCaller<(${E.map(J=>J.name)}) => ${h.name}>`,fe(Object.defineProperty(_,"name",{value:W}))}function V(o,p){return p>>>=0,(o=ft(o>>>0))==ft(p)}function le(o){return(o>>>=0)?(o=ze(o),yt(globalThis[o])):yt(globalThis)}function at(o){return o=ze(o>>>0),yt(t[o])}function Ve(o,p){return p>>>=0,o=ft(o>>>0),p=ft(p),yt(o[p])}function lt(o){9<(o>>>=0)&&(Yt[o+1]+=1)}function Je(o,p,_,h,E){return we[o>>>0](p>>>0,_>>>0,h>>>0,E>>>0)}function Mg(o,p,_,h,E){return Je(o>>>0,p>>>0,_>>>0,h>>>0,E>>>0)}function Ng(){return yt([])}function Pg(o){o=ft(o>>>0);for(var p=Array(o.length),_=0;_<o.length;_++)p[_]=o[_];return yt(p)}function Ug(o){return yt(ze(o>>>0))}function Lg(){return yt({})}function Fg(o){for(var p=ft(o>>>=0);p.length;){var _=p.pop();p.pop()(_)}ga(o)}function qg(o,p,_){p>>>=0,_>>>=0,o=ft(o>>>0),p=ft(p),_=ft(_),o[p]=_}function Wg(o,p){o=-9007199254740992>o||9007199254740992<o?NaN:Number(o),p>>>=0,o=new Date(1e3*o),(T(),L)[p>>>2>>>0]=o.getUTCSeconds(),(T(),L)[p+4>>>2>>>0]=o.getUTCMinutes(),(T(),L)[p+8>>>2>>>0]=o.getUTCHours(),(T(),L)[p+12>>>2>>>0]=o.getUTCDate(),(T(),L)[p+16>>>2>>>0]=o.getUTCMonth(),(T(),L)[p+20>>>2>>>0]=o.getUTCFullYear()-1900,(T(),L)[p+24>>>2>>>0]=o.getUTCDay(),o=(o.getTime()-Date.UTC(o.getUTCFullYear(),0,1,0,0,0,0))/864e5|0,(T(),L)[p+28>>>2>>>0]=o}var zo=o=>o%4==0&&(o%100!=0||o%400==0),Co=[0,31,60,91,121,152,182,213,244,274,305,335],Ao=[0,31,59,90,120,151,181,212,243,273,304,334];function Gg(o,p){o=-9007199254740992>o||9007199254740992<o?NaN:Number(o),p>>>=0,o=new Date(1e3*o),(T(),L)[p>>>2>>>0]=o.getSeconds(),(T(),L)[p+4>>>2>>>0]=o.getMinutes(),(T(),L)[p+8>>>2>>>0]=o.getHours(),(T(),L)[p+12>>>2>>>0]=o.getDate(),(T(),L)[p+16>>>2>>>0]=o.getMonth(),(T(),L)[p+20>>>2>>>0]=o.getFullYear()-1900,(T(),L)[p+24>>>2>>>0]=o.getDay();var _=(zo(o.getFullYear())?Co:Ao)[o.getMonth()]+o.getDate()-1|0;(T(),L)[p+28>>>2>>>0]=_,(T(),L)[p+36>>>2>>>0]=-60*o.getTimezoneOffset(),_=new Date(o.getFullYear(),6,1).getTimezoneOffset();var h=new Date(o.getFullYear(),0,1).getTimezoneOffset();o=0|(_!=h&&o.getTimezoneOffset()==Math.min(h,_)),(T(),L)[p+32>>>2>>>0]=o}function Vg(o){o>>>=0;var p=new Date((T(),L)[o+20>>>2>>>0]+1900,(T(),L)[o+16>>>2>>>0],(T(),L)[o+12>>>2>>>0],(T(),L)[o+8>>>2>>>0],(T(),L)[o+4>>>2>>>0],(T(),L)[o>>>2>>>0],0),_=(T(),L)[o+32>>>2>>>0],h=p.getTimezoneOffset(),E=new Date(p.getFullYear(),6,1).getTimezoneOffset(),O=new Date(p.getFullYear(),0,1).getTimezoneOffset(),P=Math.min(O,E);return 0>_?(T(),L)[o+32>>>2>>>0]=+(E!=O&&P==h):0<_!=(P==h)&&(E=Math.max(O,E),p.setTime(p.getTime()+6e4*((0<_?P:E)-h))),(T(),L)[o+24>>>2>>>0]=p.getDay(),_=(zo(p.getFullYear())?Co:Ao)[p.getMonth()]+p.getDate()-1|0,(T(),L)[o+28>>>2>>>0]=_,(T(),L)[o>>>2>>>0]=p.getSeconds(),(T(),L)[o+4>>>2>>>0]=p.getMinutes(),(T(),L)[o+8>>>2>>>0]=p.getHours(),(T(),L)[o+12>>>2>>>0]=p.getDate(),(T(),L)[o+16>>>2>>>0]=p.getMonth(),(T(),L)[o+20>>>2>>>0]=p.getYear(),o=p.getTime(),BigInt(isNaN(o)?-1:o/1e3)}function Ro(o,p,_,h,E,O,P){return n?Fe(16,1,o,p,_,h,E,O,P):-52}function Oo(o,p,_,h,E,O){if(n)return Fe(17,1,o,p,_,h,E,O)}var wa={},Hg=()=>performance.timeOrigin+performance.now();function Do(o,p){if(n)return Fe(18,1,o,p);if(wa[o]&&(clearTimeout(wa[o].id),delete wa[o]),!p)return 0;var _=setTimeout(()=>{delete wa[o],xr(()=>Yo(o,performance.timeOrigin+performance.now()))},p);return wa[o]={id:_,me:p},0}function jg(o,p,_,h){o>>>=0,p>>>=0,_>>>=0,h>>>=0;var E=new Date().getFullYear(),O=new Date(E,0,1).getTimezoneOffset();E=new Date(E,6,1).getTimezoneOffset();var P=Math.max(O,E);(T(),Q)[o>>>2>>>0]=60*P,(T(),L)[p>>>2>>>0]=+(O!=E),o=(p=W=>{var J=Math.abs(W);return`UTC${0<=W?"-":"+"}${String(Math.floor(J/60)).padStart(2,"0")}${String(J%60).padStart(2,"0")}`})(O),p=p(E),E<O?(Vt(o,_,17),Vt(p,h,17)):(Vt(o,h,17),Vt(p,_,17))}var Kg=()=>Date.now(),Zg=1;function Yg(o,p,_){if(_>>>=0,!(0<=o&&3>=o))return 28;if(o===0)o=Date.now();else{if(!Zg)return 52;o=performance.timeOrigin+performance.now()}return o=Math.round(1e6*o),(T(),me)[_>>>3>>>0]=BigInt(o),0}var di=[],Bo=(o,p)=>{di.length=0;for(var _;_=(T(),ne)[o++>>>0];){var h=_!=105;p+=(h&=_!=112)&&p%8?4:0,di.push(_==112?(T(),Q)[p>>>2>>>0]:_==106?(T(),me)[p>>>3>>>0]:_==105?(T(),L)[p>>>2>>>0]:(T(),Te)[p>>>3>>>0]),p+=h?8:4}return di};function Xg(o,p,_){return o>>>=0,p=Bo(p>>>0,_>>>0),yi[o](...p)}function Qg(o,p,_){return o>>>=0,p=Bo(p>>>0,_>>>0),yi[o](...p)}var Jg=()=>{};function e0(o,p){return D(rt(o>>>0,p>>>0))}var t0=()=>{throw _t+=1,"unwind"};function r0(){return 4294901760}var a0=()=>navigator.hardwareConcurrency,Sr={},cn=o=>{var p;return(p=/\bwasm-function\[\d+\]:(0x[0-9a-f]+)/.exec(o))?+p[1]:(p=/:(\d+):\d+(?:\)|$)/.exec(o))?2147483648|+p[1]:0},Mo=o=>{for(var p of o)(o=cn(p))&&(Sr[o]=p)};function n0(){var o=Error().stack.toString().split(`
`);return o[0]=="Error"&&o.shift(),Mo(o),Sr.sd=cn(o[3]),Sr.Ud=o,Sr.sd}function fn(o){if(!(o=Sr[o>>>0]))return 0;var p;if(p=/^\s+at .*\.wasm\.(.*) \(.*\)$/.exec(o))o=p[1];else if(p=/^\s+at (.*) \(.*\)$/.exec(o))o=p[1];else{if(!(p=/^(.+?)@/.exec(o)))return 0;o=p[1]}jt(fn.td??0),p=Hr(o)+1;var _=va(p);return _&&Vt(o,_,p),fn.td=_,fn.td}function i0(o){o>>>=0;var p=(T(),ne).length;if(o<=p||4294901760<o)return!1;for(var _=1;4>=_;_*=2){var h=p*(1+.2/_);h=Math.min(h,o+100663296);e:{h=(Math.min(4294901760,65536*Math.ceil(Math.max(o,h)/65536))-It.buffer.byteLength+65535)/65536|0;try{It.grow(h),re();var E=1;break e}catch{}E=void 0}if(E)return!0}return!1}function s0(o,p,_){if(o>>>=0,p>>>=0,Sr.sd==o)var h=Sr.Ud;else(h=Error().stack.toString().split(`
`))[0]=="Error"&&h.shift(),Mo(h);for(var E=3;h[E]&&cn(h[E])!=o;)++E;for(o=0;o<_&&h[o+E];++o)(T(),L)[p+4*o>>>2>>>0]=cn(h[o+E]);return o}var pi,ci={},No=()=>{if(!pi){var o,p={USER:"web_user",LOGNAME:"web_user",PATH:"/",PWD:"/",HOME:"/home/web_user",LANG:(globalThis.navigator?.language??"C").replace("-","_")+".UTF-8",_:"./this.program"};for(o in ci)ci[o]===void 0?delete p[o]:p[o]=ci[o];var _=[];for(o in p)_.push(`${o}=${p[o]}`);pi=_}return pi};function Po(o,p){if(n)return Fe(19,1,o,p);o>>>=0,p>>>=0;var _,h=0,E=0;for(_ of No()){var O=p+h;(T(),Q)[o+E>>>2>>>0]=O,h+=Vt(_,O,1/0)+1,E+=4}return 0}function Uo(o,p){if(n)return Fe(20,1,o,p);o>>>=0,p>>>=0;var _=No();for(var h of((T(),Q)[o>>>2>>>0]=_.length,o=0,_))o+=Hr(h)+1;return(T(),Q)[p>>>2>>>0]=o,0}function Lo(o){return n?Fe(21,1,o):52}function Fo(o,p,_,h,E){return n?Fe(22,1,o,p,_,h,E):52}function qo(o,p,_,h){return n?Fe(23,1,o,p,_,h):52}function Wo(o,p,_,h){return n?Fe(24,1,o,p,_,h):70}var o0=[null,[],[]];function Go(o,p,_,h){if(n)return Fe(25,1,o,p,_,h);p>>>=0,_>>>=0,h>>>=0;for(var E=0,O=0;O<_;O++){var P=(T(),Q)[p>>>2>>>0],W=(T(),Q)[p+4>>>2>>>0];p+=8;for(var J=0;J<W;J++){var ae=o,ke=(T(),ne)[P+J>>>0],Me=o0[ae];ke===0||ke===10?((ae===1?C:D)(Ka(Me)),Me.length=0):Me.push(ke)}E+=W}return(T(),Q)[h>>>2>>>0]=E,0}function u0(o){return o>>>0}n||(function(){for(var o=t.numThreads-1;o--;)Ga();gt.push(async()=>{var p=(async function(){if(!n)return Promise.all(Tt.map(vr))})();He++,await p,--He==0&&Re&&(p=Re,Re=null,p())})})(),n||(It=new WebAssembly.Memory({initial:256,maximum:65536,shared:!0}),re()),t.wasmBinary&&(y=t.wasmBinary),t.stackSave=()=>Ee(),t.stackRestore=o=>Se(o),t.stackAlloc=o=>hi(o),t.setValue=function(o,p,_="i8"){switch(_.endsWith("*")&&(_="*"),_){case"i1":case"i8":(T(),oe)[o>>>0]=p;break;case"i16":(T(),H)[o>>>1>>>0]=p;break;case"i32":(T(),L)[o>>>2>>>0]=p;break;case"i64":(T(),me)[o>>>3>>>0]=BigInt(p);break;case"float":(T(),Y)[o>>>2>>>0]=p;break;case"double":(T(),Te)[o>>>3>>>0]=p;break;case"*":(T(),Q)[o>>>2>>>0]=p;break;default:Ge(`invalid type for setValue: ${_}`)}},t.getValue=function(o,p="i8"){switch(p.endsWith("*")&&(p="*"),p){case"i1":case"i8":return(T(),oe)[o>>>0];case"i16":return(T(),H)[o>>>1>>>0];case"i32":return(T(),L)[o>>>2>>>0];case"i64":return(T(),me)[o>>>3>>>0];case"float":return(T(),Y)[o>>>2>>>0];case"double":return(T(),Te)[o>>>3>>>0];case"*":return(T(),Q)[o>>>2>>>0];default:Ge(`invalid type for getValue: ${p}`)}},t.UTF8ToString=rt,t.stringToUTF8=Vt,t.lengthBytesUTF8=Hr;var Vo,Ho,mn,jt,va,fi,jo,Ko,Zo,mi,Yo,Xo,Ce,ba,Qo,Se,hi,Ee,Jo,gi,eu,tu,ru,_i,au,nu,iu,su,ou,uu,lu,du,pu,cu,fu,mu,hu,gu,_u,yu,wu,vu,bu,$u,xu,ku,Su,Eu,Tu,Iu,zu,Cu,Au,Ru,Ou,Du,Bu,Mu,Nu,Pu,Uu,Lu,Fu,qu,Wu,Xt,l0=[qt,ia,Gt,Za,Ya,Gr,$,qe,Xa,fa,Qa,Ja,en,tn,rn,an,Ro,Oo,Do,Po,Uo,Lo,Fo,qo,Wo,Go],yi={1124124:(o,p,_,h,E)=>{if(t===void 0||!t.jd)return 1;if((o=rt(Number(o>>>0))).startsWith("./")&&(o=o.substring(2)),!(o=t.jd.get(o)))return 2;if(p=Number(p>>>0),_=Number(_>>>0),h=Number(h>>>0),p+_>o.byteLength)return 3;try{let O=o.subarray(p,p+_);switch(E){case 0:(T(),ne).set(O,h>>>0);break;case 1:t.ae?t.ae(h,O):t.Td(h,O);break;default:return 4}return 0}catch{return 4}},1124948:()=>typeof navigator<"u"&&navigator.de?1:0,1125020:(o,p,_)=>{t.Dd(o,(T(),ne).subarray(p>>>0,p+_>>>0))},1125084:()=>t.ce(),1125126:o=>{t.Cd(o)},1125163:()=>{t.Md()},1125194:()=>{t.Nd()},1125223:()=>{t.Rd()},1125248:o=>t.Ld(o),1125281:o=>t.Pd(o),1125313:(o,p,_)=>{t.rd(Number(o),Number(p),Number(_),!0)},1125376:(o,p,_)=>{t.rd(Number(o),Number(p),Number(_))},1125433:()=>typeof wasmOffsetConverter<"u",1125490:o=>{t.ic("Abs",o,void 0)},1125541:o=>{t.ic("Neg",o,void 0)},1125592:o=>{t.ic("Floor",o,void 0)},1125645:o=>{t.ic("Ceil",o,void 0)},1125697:o=>{t.ic("Reciprocal",o,void 0)},1125755:o=>{t.ic("Sqrt",o,void 0)},1125807:o=>{t.ic("Exp",o,void 0)},1125858:o=>{t.ic("Erf",o,void 0)},1125909:o=>{t.ic("Sigmoid",o,void 0)},1125964:(o,p,_)=>{t.ic("HardSigmoid",o,{alpha:p,beta:_})},1126043:o=>{t.ic("HardSwish",o,void 0)},1126100:o=>{t.ic("Log",o,void 0)},1126151:o=>{t.ic("Sin",o,void 0)},1126202:o=>{t.ic("Cos",o,void 0)},1126253:o=>{t.ic("Tan",o,void 0)},1126304:o=>{t.ic("Asin",o,void 0)},1126356:o=>{t.ic("Acos",o,void 0)},1126408:o=>{t.ic("Atan",o,void 0)},1126460:o=>{t.ic("Sinh",o,void 0)},1126512:o=>{t.ic("Cosh",o,void 0)},1126564:o=>{t.ic("Asinh",o,void 0)},1126617:o=>{t.ic("Acosh",o,void 0)},1126670:o=>{t.ic("Atanh",o,void 0)},1126723:o=>{t.ic("Tanh",o,void 0)},1126775:o=>{t.ic("Not",o,void 0)},1126826:(o,p,_)=>{t.ic("Clip",o,{min:p,max:_})},1126895:o=>{t.ic("Clip",o,void 0)},1126947:(o,p)=>{t.ic("Elu",o,{alpha:p})},1127005:o=>{t.ic("Gelu",o,void 0)},1127057:o=>{t.ic("Relu",o,void 0)},1127109:(o,p)=>{t.ic("LeakyRelu",o,{alpha:p})},1127173:(o,p)=>{t.ic("ThresholdedRelu",o,{alpha:p})},1127243:(o,p)=>{t.ic("Cast",o,{to:p})},1127301:o=>{t.ic("Add",o,void 0)},1127352:o=>{t.ic("Sub",o,void 0)},1127403:o=>{t.ic("Mul",o,void 0)},1127454:o=>{t.ic("Div",o,void 0)},1127505:o=>{t.ic("Pow",o,void 0)},1127556:o=>{t.ic("Equal",o,void 0)},1127609:o=>{t.ic("Greater",o,void 0)},1127664:o=>{t.ic("GreaterOrEqual",o,void 0)},1127726:o=>{t.ic("Less",o,void 0)},1127778:o=>{t.ic("LessOrEqual",o,void 0)},1127837:(o,p,_,h,E)=>{t.ic("ReduceMean",o,{keepDims:!!p,noopWithEmptyAxes:!!_,axes:h?Array.from((T(),L).subarray(Number(h)>>>0,Number(E)>>>0)):[]})},1128012:(o,p,_,h,E)=>{t.ic("ReduceMax",o,{keepDims:!!p,noopWithEmptyAxes:!!_,axes:h?Array.from((T(),L).subarray(Number(h)>>>0,Number(E)>>>0)):[]})},1128186:(o,p,_,h,E)=>{t.ic("ReduceMin",o,{keepDims:!!p,noopWithEmptyAxes:!!_,axes:h?Array.from((T(),L).subarray(Number(h)>>>0,Number(E)>>>0)):[]})},1128360:(o,p,_,h,E)=>{t.ic("ReduceProd",o,{keepDims:!!p,noopWithEmptyAxes:!!_,axes:h?Array.from((T(),L).subarray(Number(h)>>>0,Number(E)>>>0)):[]})},1128535:(o,p,_,h,E)=>{t.ic("ReduceSum",o,{keepDims:!!p,noopWithEmptyAxes:!!_,axes:h?Array.from((T(),L).subarray(Number(h)>>>0,Number(E)>>>0)):[]})},1128709:(o,p,_,h,E)=>{t.ic("ReduceL1",o,{keepDims:!!p,noopWithEmptyAxes:!!_,axes:h?Array.from((T(),L).subarray(Number(h)>>>0,Number(E)>>>0)):[]})},1128882:(o,p,_,h,E)=>{t.ic("ReduceL2",o,{keepDims:!!p,noopWithEmptyAxes:!!_,axes:h?Array.from((T(),L).subarray(Number(h)>>>0,Number(E)>>>0)):[]})},1129055:(o,p,_,h,E)=>{t.ic("ReduceLogSum",o,{keepDims:!!p,noopWithEmptyAxes:!!_,axes:h?Array.from((T(),L).subarray(Number(h)>>>0,Number(E)>>>0)):[]})},1129232:(o,p,_,h,E)=>{t.ic("ReduceSumSquare",o,{keepDims:!!p,noopWithEmptyAxes:!!_,axes:h?Array.from((T(),L).subarray(Number(h)>>>0,Number(E)>>>0)):[]})},1129412:(o,p,_,h,E)=>{t.ic("ReduceLogSumExp",o,{keepDims:!!p,noopWithEmptyAxes:!!_,axes:h?Array.from((T(),L).subarray(Number(h)>>>0,Number(E)>>>0)):[]})},1129592:o=>{t.ic("Where",o,void 0)},1129645:(o,p,_)=>{t.ic("Transpose",o,{perm:p?Array.from((T(),L).subarray(Number(p)>>>0,Number(_)>>>0)):[]})},1129769:(o,p,_,h)=>{t.ic("DepthToSpace",o,{blocksize:p,mode:rt(_),format:h?"NHWC":"NCHW"})},1129902:(o,p,_,h)=>{t.ic("DepthToSpace",o,{blocksize:p,mode:rt(_),format:h?"NHWC":"NCHW"})},1130035:(o,p,_,h)=>{t.ic("DFT",o,{axis:p,inverse:_,onesided:h})},1130127:(o,p,_,h,E,O,P,W,J,ae,ke,Me,je,Ye,lr)=>{t.ic("ConvTranspose",o,{format:J?"NHWC":"NCHW",autoPad:p,dilations:[_],group:h,kernelShape:[E],pads:[O,P],strides:[W],wIsConst:()=>!!(T(),oe)[ae>>>0],outputPadding:ke?Array.from((T(),L).subarray(Number(ke)>>>0,Number(Me)>>>0)):[],outputShape:je?Array.from((T(),L).subarray(Number(je)>>>0,Number(Ye)>>>0)):[],activation:rt(lr)})},1130560:(o,p,_,h,E,O,P,W,J,ae,ke,Me,je,Ye)=>{t.ic("ConvTranspose",o,{format:W?"NHWC":"NCHW",autoPad:p,dilations:Array.from((T(),L).subarray(Number(_)>>>0,(Number(_)>>>0)+2>>>0)),group:h,kernelShape:Array.from((T(),L).subarray(Number(E)>>>0,(Number(E)>>>0)+2>>>0)),pads:Array.from((T(),L).subarray(Number(O)>>>0,(Number(O)>>>0)+4>>>0)),strides:Array.from((T(),L).subarray(Number(P)>>>0,(Number(P)>>>0)+2>>>0)),wIsConst:()=>!!(T(),oe)[J>>>0],outputPadding:ae?Array.from((T(),L).subarray(Number(ae)>>>0,Number(ke)>>>0)):[],outputShape:Me?Array.from((T(),L).subarray(Number(Me)>>>0,Number(je)>>>0)):[],activation:rt(Ye)})},1131221:(o,p,_,h,E,O,P,W,J,ae,ke,Me,je,Ye,lr)=>{t.ic("ConvTranspose",o,{format:J?"NHWC":"NCHW",autoPad:p,dilations:[_],group:h,kernelShape:[E],pads:[O,P],strides:[W],wIsConst:()=>!!(T(),oe)[ae>>>0],outputPadding:ke?Array.from((T(),L).subarray(Number(ke)>>>0,Number(Me)>>>0)):[],outputShape:je?Array.from((T(),L).subarray(Number(je)>>>0,Number(Ye)>>>0)):[],activation:rt(lr)})},1131654:(o,p,_,h,E,O,P,W,J,ae,ke,Me,je,Ye)=>{t.ic("ConvTranspose",o,{format:W?"NHWC":"NCHW",autoPad:p,dilations:Array.from((T(),L).subarray(Number(_)>>>0,(Number(_)>>>0)+2>>>0)),group:h,kernelShape:Array.from((T(),L).subarray(Number(E)>>>0,(Number(E)>>>0)+2>>>0)),pads:Array.from((T(),L).subarray(Number(O)>>>0,(Number(O)>>>0)+4>>>0)),strides:Array.from((T(),L).subarray(Number(P)>>>0,(Number(P)>>>0)+2>>>0)),wIsConst:()=>!!(T(),oe)[J>>>0],outputPadding:ae?Array.from((T(),L).subarray(Number(ae)>>>0,Number(ke)>>>0)):[],outputShape:Me?Array.from((T(),L).subarray(Number(Me)>>>0,Number(je)>>>0)):[],activation:rt(Ye)})},1132315:(o,p)=>{t.ic("GlobalAveragePool",o,{format:p?"NHWC":"NCHW"})},1132406:(o,p,_,h,E,O,P,W,J,ae,ke,Me,je,Ye)=>{t.ic("AveragePool",o,{format:Ye?"NHWC":"NCHW",auto_pad:p,ceil_mode:_,count_include_pad:h,storage_order:E,dilations:O?Array.from((T(),L).subarray(Number(O)>>>0,Number(P)>>>0)):[],kernel_shape:W?Array.from((T(),L).subarray(Number(W)>>>0,Number(J)>>>0)):[],pads:ae?Array.from((T(),L).subarray(Number(ae)>>>0,Number(ke)>>>0)):[],strides:Me?Array.from((T(),L).subarray(Number(Me)>>>0,Number(je)>>>0)):[]})},1132885:(o,p)=>{t.ic("GlobalAveragePool",o,{format:p?"NHWC":"NCHW"})},1132976:(o,p,_,h,E,O,P,W,J,ae,ke,Me,je,Ye)=>{t.ic("AveragePool",o,{format:Ye?"NHWC":"NCHW",auto_pad:p,ceil_mode:_,count_include_pad:h,storage_order:E,dilations:O?Array.from((T(),L).subarray(Number(O)>>>0,Number(P)>>>0)):[],kernel_shape:W?Array.from((T(),L).subarray(Number(W)>>>0,Number(J)>>>0)):[],pads:ae?Array.from((T(),L).subarray(Number(ae)>>>0,Number(ke)>>>0)):[],strides:Me?Array.from((T(),L).subarray(Number(Me)>>>0,Number(je)>>>0)):[]})},1133455:(o,p)=>{t.ic("GlobalMaxPool",o,{format:p?"NHWC":"NCHW"})},1133542:(o,p,_,h,E,O,P,W,J,ae,ke,Me,je,Ye)=>{t.ic("MaxPool",o,{format:Ye?"NHWC":"NCHW",auto_pad:p,ceil_mode:_,count_include_pad:h,storage_order:E,dilations:O?Array.from((T(),L).subarray(Number(O)>>>0,Number(P)>>>0)):[],kernel_shape:W?Array.from((T(),L).subarray(Number(W)>>>0,Number(J)>>>0)):[],pads:ae?Array.from((T(),L).subarray(Number(ae)>>>0,Number(ke)>>>0)):[],strides:Me?Array.from((T(),L).subarray(Number(Me)>>>0,Number(je)>>>0)):[]})},1134017:(o,p)=>{t.ic("GlobalMaxPool",o,{format:p?"NHWC":"NCHW"})},1134104:(o,p,_,h,E,O,P,W,J,ae,ke,Me,je,Ye)=>{t.ic("MaxPool",o,{format:Ye?"NHWC":"NCHW",auto_pad:p,ceil_mode:_,count_include_pad:h,storage_order:E,dilations:O?Array.from((T(),L).subarray(Number(O)>>>0,Number(P)>>>0)):[],kernel_shape:W?Array.from((T(),L).subarray(Number(W)>>>0,Number(J)>>>0)):[],pads:ae?Array.from((T(),L).subarray(Number(ae)>>>0,Number(ke)>>>0)):[],strides:Me?Array.from((T(),L).subarray(Number(Me)>>>0,Number(je)>>>0)):[]})},1134579:(o,p,_,h,E)=>{t.ic("Gemm",o,{alpha:p,beta:_,transA:h,transB:E})},1134683:o=>{t.ic("MatMul",o,void 0)},1134737:(o,p,_,h)=>{t.ic("ArgMax",o,{keepDims:!!p,selectLastIndex:!!_,axis:h})},1134845:(o,p,_,h)=>{t.ic("ArgMin",o,{keepDims:!!p,selectLastIndex:!!_,axis:h})},1134953:(o,p)=>{t.ic("Softmax",o,{axis:p})},1135016:(o,p)=>{t.ic("Concat",o,{axis:p})},1135076:(o,p,_,h,E)=>{t.ic("Split",o,{axis:p,numOutputs:_,splitSizes:h?Array.from((T(),L).subarray(Number(h)>>>0,Number(E)>>>0)):[]})},1135232:o=>{t.ic("Expand",o,void 0)},1135286:(o,p)=>{t.ic("Gather",o,{axis:Number(p)})},1135357:(o,p)=>{t.ic("GatherElements",o,{axis:Number(p)})},1135436:(o,p)=>{t.ic("GatherND",o,{batch_dims:Number(p)})},1135515:(o,p,_,h,E,O,P,W,J,ae,ke)=>{t.ic("Resize",o,{antialias:p,axes:_?Array.from((T(),L).subarray(Number(_)>>>0,Number(h)>>>0)):[],coordinateTransformMode:rt(E),cubicCoeffA:O,excludeOutside:P,extrapolationValue:W,keepAspectRatioPolicy:rt(J),mode:rt(ae),nearestMode:rt(ke)})},1135877:(o,p,_,h,E,O,P)=>{t.ic("Slice",o,{starts:p?Array.from((T(),L).subarray(Number(p)>>>0,Number(_)>>>0)):[],ends:h?Array.from((T(),L).subarray(Number(h)>>>0,Number(E)>>>0)):[],axes:O?Array.from((T(),L).subarray(Number(O)>>>0,Number(P)>>>0)):[]})},1136141:o=>{t.ic("Tile",o,void 0)},1136193:(o,p,_)=>{t.ic("InstanceNormalization",o,{epsilon:p,format:_?"NHWC":"NCHW"})},1136307:(o,p,_)=>{t.ic("InstanceNormalization",o,{epsilon:p,format:_?"NHWC":"NCHW"})},1136421:o=>{t.ic("Range",o,void 0)},1136474:(o,p)=>{t.ic("Einsum",o,{equation:rt(p)})},1136555:(o,p,_,h,E)=>{t.ic("Pad",o,{mode:p,value:_,pads:h?Array.from((T(),L).subarray(Number(h)>>>0,Number(E)>>>0)):[]})},1136698:(o,p,_,h,E,O)=>{t.ic("BatchNormalization",o,{epsilon:p,momentum:_,spatial:!!E,trainingMode:!!h,format:O?"NHWC":"NCHW"})},1136867:(o,p,_,h,E,O)=>{t.ic("BatchNormalization",o,{epsilon:p,momentum:_,spatial:!!E,trainingMode:!!h,format:O?"NHWC":"NCHW"})},1137036:(o,p,_)=>{t.ic("CumSum",o,{exclusive:Number(p),reverse:Number(_)})},1137133:(o,p,_)=>{t.ic("DequantizeLinear",o,{axis:p,blockSize:_})},1137223:(o,p,_,h,E)=>{t.ic("GridSample",o,{align_corners:p,mode:rt(_),padding_mode:rt(h),format:E?"NHWC":"NCHW"})},1137393:(o,p,_,h,E)=>{t.ic("GridSample",o,{align_corners:p,mode:rt(_),padding_mode:rt(h),format:E?"NHWC":"NCHW"})},1137563:(o,p)=>{t.ic("ScatterND",o,{reduction:rt(p)})},1137648:(o,p,_,h,E,O,P,W,J)=>{t.ic("Attention",o,{numHeads:p,isUnidirectional:_,maskFilterValue:h,scale:E,doRotary:O,qkvHiddenSizes:P?Array.from((T(),L).subarray(Number(W)>>>0,Number(W)+P>>>0)):[],pastPresentShareBuffer:!!J})},1137920:o=>{t.ic("BiasAdd",o,void 0)},1137975:o=>{t.ic("BiasSplitGelu",o,void 0)},1138036:o=>{t.ic("FastGelu",o,void 0)},1138092:(o,p,_,h,E,O,P,W,J,ae,ke,Me,je,Ye,lr,wi)=>{t.ic("Conv",o,{format:Me?"NHWC":"NCHW",auto_pad:p,dilations:_?Array.from((T(),L).subarray(Number(_)>>>0,Number(h)>>>0)):[],group:E,kernel_shape:O?Array.from((T(),L).subarray(Number(O)>>>0,Number(P)>>>0)):[],pads:W?Array.from((T(),L).subarray(Number(W)>>>0,Number(J)>>>0)):[],strides:ae?Array.from((T(),L).subarray(Number(ae)>>>0,Number(ke)>>>0)):[],w_is_const:()=>!!(T(),oe)[Number(je)>>>0],activation:rt(Ye),activation_params:lr?Array.from((T(),Y).subarray(Number(lr)>>>0,Number(wi)>>>0)):[]})},1138676:o=>{t.ic("Gelu",o,void 0)},1138728:(o,p,_,h,E,O,P,W,J)=>{t.ic("GroupQueryAttention",o,{numHeads:p,kvNumHeads:_,scale:h,softcap:E,doRotary:O,rotaryInterleaved:P,smoothSoftmax:W,localWindowSize:J})},1138945:(o,p,_,h)=>{t.ic("LayerNormalization",o,{axis:p,epsilon:_,simplified:!!h})},1139056:(o,p,_,h)=>{t.ic("LayerNormalization",o,{axis:p,epsilon:_,simplified:!!h})},1139167:(o,p,_,h,E,O)=>{t.ic("MatMulNBits",o,{k:p,n:_,accuracyLevel:h,bits:E,blockSize:O})},1139294:(o,p,_,h,E,O)=>{t.ic("MultiHeadAttention",o,{numHeads:p,isUnidirectional:_,maskFilterValue:h,scale:E,doRotary:O})},1139453:(o,p)=>{t.ic("QuickGelu",o,{alpha:p})},1139517:(o,p,_,h,E)=>{t.ic("RotaryEmbedding",o,{interleaved:!!p,numHeads:_,rotaryEmbeddingDim:h,scale:E})},1139656:(o,p,_)=>{t.ic("SkipLayerNormalization",o,{epsilon:p,simplified:!!_})},1139758:(o,p,_)=>{t.ic("SkipLayerNormalization",o,{epsilon:p,simplified:!!_})},1139860:(o,p,_,h)=>{t.ic("GatherBlockQuantized",o,{gatherAxis:p,quantizeAxis:_,blockSize:h})},1139981:o=>{t.Qd(o)},1140015:(o,p)=>t.Sd(Number(o),Number(p),t.hd.Vd,t.hd.errors)};function d0(o,p,_){return ye(async()=>{await t.Od(Number(o),Number(p),Number(_))})}function p0(){return typeof wasmOffsetConverter<"u"}function c0(o,p,_,h){var E=Ee();try{return pu(o,p,_,h)}catch(O){if(Se(E),O!==O+0)throw O;Ce(1,0)}}function f0(o,p,_){var h=Ee();try{return lu(o,p,_)}catch(E){if(Se(h),E!==E+0)throw E;Ce(1,0)}}function m0(o){var p=Ee();try{ou(o)}catch(_){if(Se(p),_!==_+0)throw _;Ce(1,0)}}function h0(o,p){var _=Ee();try{return _i(o,p)}catch(h){if(Se(_),h!==h+0)throw h;Ce(1,0)}}function g0(o,p,_){var h=Ee();try{ru(o,p,_)}catch(E){if(Se(h),E!==E+0)throw E;Ce(1,0)}}function _0(o,p,_,h){var E=Ee();try{return gu(o,p,_,h)}catch(O){if(Se(E),O!==O+0)throw O;Ce(1,0)}}function y0(o,p){var _=Ee();try{cu(o,p)}catch(h){if(Se(_),h!==h+0)throw h;Ce(1,0)}}function w0(o,p,_,h,E,O,P){var W=Ee();try{return du(o,p,_,h,E,O,P)}catch(J){if(Se(W),J!==J+0)throw J;Ce(1,0)}}function v0(o,p,_,h,E,O){var P=Ee();try{au(o,p,_,h,E,O)}catch(W){if(Se(P),W!==W+0)throw W;Ce(1,0)}}function b0(o,p,_,h){var E=Ee();try{iu(o,p,_,h)}catch(O){if(Se(E),O!==O+0)throw O;Ce(1,0)}}function $0(o,p,_,h,E){var O=Ee();try{uu(o,p,_,h,E)}catch(P){if(Se(O),P!==P+0)throw P;Ce(1,0)}}function x0(o,p,_,h,E,O,P){var W=Ee();try{mu(o,p,_,h,E,O,P)}catch(J){if(Se(W),J!==J+0)throw J;Ce(1,0)}}function k0(o,p,_,h,E,O,P){var W=Ee();try{hu(o,p,_,h,E,O,P)}catch(J){if(Se(W),J!==J+0)throw J;Ce(1,0)}}function S0(o,p,_,h,E,O,P,W){var J=Ee();try{vu(o,p,_,h,E,O,P,W)}catch(ae){if(Se(J),ae!==ae+0)throw ae;Ce(1,0)}}function E0(o,p,_,h,E){var O=Ee();try{return fu(o,p,_,h,E)}catch(P){if(Se(O),P!==P+0)throw P;Ce(1,0)}}function T0(o,p,_){var h=Ee();try{return su(o,p,_)}catch(E){if(Se(h),E!==E+0)throw E;Ce(1,0)}}function I0(o,p,_,h,E,O,P,W){var J=Ee();try{bu(o,p,_,h,E,O,P,W)}catch(ae){if(Se(J),ae!==ae+0)throw ae;Ce(1,0)}}function z0(o,p,_,h,E,O,P,W,J,ae,ke,Me){var je=Ee();try{_u(o,p,_,h,E,O,P,W,J,ae,ke,Me)}catch(Ye){if(Se(je),Ye!==Ye+0)throw Ye;Ce(1,0)}}function C0(o,p,_){var h=Ee();try{return $u(o,p,_)}catch(E){if(Se(h),E!==E+0)throw E;return Ce(1,0),0n}}function A0(o,p,_,h,E,O,P,W,J){var ae=Ee();try{nu(o,p,_,h,E,O,P,W,J)}catch(ke){if(Se(ae),ke!==ke+0)throw ke;Ce(1,0)}}function R0(o){var p=Ee();try{return xu(o)}catch(_){if(Se(p),_!==_+0)throw _;Ce(1,0)}}function O0(o,p){var _=Ee();try{return Pu(o,p)}catch(h){if(Se(_),h!==h+0)throw h;return Ce(1,0),0n}}function D0(o,p,_,h){var E=Ee();try{return ku(o,p,_,h)}catch(O){if(Se(E),O!==O+0)throw O;Ce(1,0)}}function B0(o,p,_,h,E,O,P){var W=Ee();try{Uu(o,p,_,h,E,O,P)}catch(J){if(Se(W),J!==J+0)throw J;Ce(1,0)}}function M0(o){var p=Ee();try{return Su(o)}catch(_){if(Se(p),_!==_+0)throw _;return Ce(1,0),0n}}function N0(o,p,_,h,E){var O=Ee();try{return Au(o,p,_,h,E)}catch(P){if(Se(O),P!==P+0)throw P;Ce(1,0)}}function P0(o,p,_,h,E,O){var P=Ee();try{return Ru(o,p,_,h,E,O)}catch(W){if(Se(P),W!==W+0)throw W;Ce(1,0)}}function U0(o,p,_,h,E,O){var P=Ee();try{return yu(o,p,_,h,E,O)}catch(W){if(Se(P),W!==W+0)throw W;Ce(1,0)}}function L0(o,p,_,h,E,O){var P=Ee();try{return Ou(o,p,_,h,E,O)}catch(W){if(Se(P),W!==W+0)throw W;Ce(1,0)}}function F0(o,p,_,h,E,O,P,W){var J=Ee();try{return wu(o,p,_,h,E,O,P,W)}catch(ae){if(Se(J),ae!==ae+0)throw ae;Ce(1,0)}}function q0(o,p,_,h,E){var O=Ee();try{return Du(o,p,_,h,E)}catch(P){if(Se(O),P!==P+0)throw P;return Ce(1,0),0n}}function W0(o,p,_,h){var E=Ee();try{return Bu(o,p,_,h)}catch(O){if(Se(E),O!==O+0)throw O;Ce(1,0)}}function G0(o,p,_,h){var E=Ee();try{return Mu(o,p,_,h)}catch(O){if(Se(E),O!==O+0)throw O;Ce(1,0)}}function V0(o,p,_,h,E,O,P,W,J,ae,ke,Me){var je=Ee();try{return Nu(o,p,_,h,E,O,P,W,J,ae,ke,Me)}catch(Ye){if(Se(je),Ye!==Ye+0)throw Ye;Ce(1,0)}}function H0(o,p,_,h,E,O,P,W,J,ae,ke){var Me=Ee();try{zu(o,p,_,h,E,O,P,W,J,ae,ke)}catch(je){if(Se(Me),je!==je+0)throw je;Ce(1,0)}}function j0(o,p,_,h,E,O,P,W,J,ae,ke,Me,je,Ye,lr,wi){var X0=Ee();try{Cu(o,p,_,h,E,O,P,W,J,ae,ke,Me,je,Ye,lr,wi)}catch(vi){if(Se(X0),vi!==vi+0)throw vi;Ce(1,0)}}function K0(o,p,_){var h=Ee();try{return Eu(o,p,_)}catch(E){if(Se(h),E!==E+0)throw E;Ce(1,0)}}function Z0(o,p,_){var h=Ee();try{return Tu(o,p,_)}catch(E){if(Se(h),E!==E+0)throw E;Ce(1,0)}}function Y0(o,p,_,h){var E=Ee();try{Iu(o,p,_,h)}catch(O){if(Se(E),O!==O+0)throw O;Ce(1,0)}}function hn(){if(0<He)Re=hn;else if(n)I?.(t),se();else{for(var o=gt;0<o.length;)o.shift()(t);0<He?Re=hn:(t.calledRun=!0,M||(se(),I?.(t)))}}return n||(Xt=await Qe(),hn()),t.PTR_SIZE=4,ie?t:new Promise((o,p)=>{I=o,z=p})}var Lt,Us,e_,t_,r_,a_,Z,ra,n_,Na,Xr,Qt,bi,Br,$i,Dc,Bc,Ls,i_,Mc,s_,xi,ot,Nc,Xe,o_,Pa,ki,$t,mt,fr,mr,Fs,qs,Pc,Lc,Fc,u_,gn,qc,Wc,Gc,Vc,Hc,l_,Rr,Oa,Si,jc,d_,Kc,Zc,p_,vt,Ws,Ft,Yc,Xc,c_,Gs,f_,Vs,m_,h_,g_,__,y_,Jc,xt,Hs,ef,Ei,Ti,tf,w_,rf,af,Xu,v_,Ii,ks,Qu,wt,nf,_n,Ju,el,zi,tl,Ci,sf,Ai,of,js,Ri,yn,$a,Oi,rl,al,nl,Ks,Ue,Ur,Ut,Rn,Pe,Zs,uf,b_,il,sl,ol,Er,ul,lf,$_,Or,tr,Dr,Un,On,Ys,Xs,Ss,ge,Ln,Qs,ll,dl,pl,cl,Js,fl,De,rr,ml,ea,q,Dn,df,pf,cf,ve,eo,ff,Di,hl,Bi,gl,Mi,_l,Ni,Pi,Ui,yl,mf,x_,xa,wl,hf,k_,to,Li,wn,vn,vl,bl,Fi,Es,$l,gf,S_,xl,Le,tt,ta,bn,st,it,ce,et,Ts,Jr,hr,de,ka,G,ue,_f,ro,kl,yf,be,Sl,qi,El,Tl,Il,zl,bt,wf,vf,gr,Cl,Al,Rl,Ol,Dl,Bl,Ml,Nl,Pl,Ul,Dt,bf,$f,xf,kf,Sf,Ef,Tf,If,zf,Cf,E_,Bt,Ll,Bn,Is,Mt,Fl,ql,Wl,Gl,Vl,Hl,jl,Kl,Zl,Yl,Nt,Af,Rf,Of,Df,Bf,Mf,Nf,Pf,Uf,Lf,ao,Wi,Ff,qf,zs,T_,Xl,$n,Ql,Jl,ed,Ua,td,Wf,no,rd,ad,nd,Gf,I_,id,sd,Vf,z_,od,Ne,Hf,jf,Kf,Zf,Yf,Xf,Qf,Jf,em,ud,tm,rm,am,nm,Da,im,An,sm,om,um,lm,dm,pm,cm,fm,mm,hm,gm,_m,ym,wm,vm,bm,$m,Gi,xm,Cs,As,km,Sm,Em,ld,dd,Tm,io,pd,cd,Im,C_,fd,md,Pt,zm,Cm,Am,Rm,Om,Dm,Bm,Mm,Nm,Pm,A_,hd,gd,Um,Lm,R_,Mr,Nr,Pr,so,Lr,ut,Fm,oo,qm,O_,Ma,uo,lo,_d,yd,Rs,Vi,wd,Os,vd,Mn,po,bd,Wm,D_,$d,Hi,Sa,xd,ji,kd,Gm,Vm,B_,Hm,jm,M_,Sd,xn,Ed,kn,Ds,Ki,Td,Id,Bs,N_,Km,P_,zd,Cd,Ad,Zi,Zm,Rd,Yi,Od,Ym,U_,Dd,Xm,Qm,L_,Bd,Md,Nd,Jm,eh,F_,Jt,Ea,Sn,Xi,dr,Pd,Ud,Ld,Qi,Ji,es,Fd,qd,ts,Wd,th,rh,q_,En,Ta,rs,Gd,Vd,Hd,jd,as,Kd,ah,nh,W_,Zd,ns,Yd,Xd,ih,G_,Qd,sh,V_,Jd,ep,oh,uh,H_,tp,lh,dh,j_,rp,ap,ph,ch,K_,np,ip,fh,mh,Z_,sp,op,hh,gh,Y_,Kt,er,Tr,Ir,up,lp,dp,pp,cp,fp,mp,hp,_h,yh,X_,dt,gp,wh,is,_p,Ba,vh,bh,yp,wp,vp,bp,Ms,$h,xh,kh,$p,Nn,Sh,Eh,xp,kp,ss,Sp,Th,Q_,os,Ep,Tp,Ih,J_,Ip,zp,zh,e1,Cp,Ch,t1,Ap,Rp,Op,Ah,Rh,r1,Dp,Bp,Mp,Np,Pp,Up,Lp,Fp,Oh,a1,Ia,us,ls,ds,ps,qp,Wp,cs,fs,Dh,Bh,ms,Mh,Nh,hs,Ph,Uh,Lh,Fh,n1,Gp,Vp,qh,Wh,i1,Hp,jp,Gh,s1,Kp,Zp,Vh,Hh,o1,Yp,Xp,Qp,gs,Jp,ec,tc,rc,ac,nc,ic,sc,_s,oc,uc,lc,dc,pc,jh,Kh,u1,cc,fc,Zh,l1,mc,za,hc,ys,gc,_c,Yh,Xh,d1,yc,wc,Qh,Jh,p1,ws,vc,bc,$c,eg,c1,xc,kc,tg,f1,rg,m1,ag,h1,ng,Sc,Ec,Tc,ig,g1,sg,Tn,Ic,og,_1,zc,co,fo,pr,Cc,vs,Pn,mo,ho,Ca,Ac,zr,lg,dg,bs,go,_o,yo,pg,Zt,Et,Qr,Aa,Ra,In,$s,zn,Cr,Ar,Rc,cg,fg,mg,hg,gg,_g,yg,wg,vg,wo,vo,bg,xs,Oc,$g,y1,xg,w1,kg,Ns,Ps,Sg,v1,b1,$1,Tg=Vu(()=>{Lt={};Us=Object.defineProperty,e_=Object.getOwnPropertyDescriptor,t_=Object.getOwnPropertyNames,r_=Object.prototype.hasOwnProperty,a_=(e=>typeof Ot<"u"?Ot:typeof Proxy<"u"?new Proxy(e,{get:(t,r)=>(typeof Ot<"u"?Ot:t)[r]}):e)(function(e){if(typeof Ot<"u")return Ot.apply(this,arguments);throw Error('Dynamic require of "'+e+'" is not supported')}),Z=(e,t,r)=>()=>{if(r)throw r[0];try{return e&&(t=e(e=0)),t}catch(a){throw r=[a],a}},ra=(e,t)=>{for(var r in t)Us(e,r,{get:t[r],enumerable:!0})},n_=(e,t,r,a)=>{if(t&&typeof t=="object"||typeof t=="function")for(let n of t_(t))!r_.call(e,n)&&n!==r&&Us(e,n,{get:()=>t[n],enumerable:!(a=e_(t,n))||a.enumerable});return e},Na=e=>n_(Us({},"__esModule",{value:!0}),e),Ls=Z(()=>{"use strict";Xr=new Map,Qt=[],bi=new WeakMap,Br=(e,t,r)=>{if(t&&typeof t.init=="function"&&typeof t.createInferenceSessionHandler=="function"){let a=Xr.get(e);if(a===void 0)Xr.set(e,{backend:t,priority:r});else{if(a.priority>r)return;if(a.priority===r&&a.backend!==t)throw new Error(`cannot register backend "${e}" using priority ${r}`)}if(r>=0){let n=Qt.indexOf(e);n!==-1&&Qt.splice(n,1);for(let i=0;i<Qt.length;i++)if(Xr.get(Qt[i]).priority<=r){Qt.splice(i,0,e);return}Qt.push(e)}return}throw new TypeError("not a valid backend")},$i=async e=>{let t=Xr.get(e);if(!t)return"backend not found.";if(t.initialized)return t.backend;if(t.aborted)return t.error;{let r=!!t.initPromise;try{if(!r){let a=t.backend,n=bi.get(a);t.initPromise=n?n.then(async()=>a.init(e),async()=>a.init(e)):a.init(e),bi.set(a,t.initPromise)}return await t.initPromise,t.initialized=!0,t.backend}catch(a){return r||(t.error=`${a}`,t.aborted=!0),t.error}finally{delete t.initPromise}}},Dc=async e=>{let t=e.executionProviders||[],r=t.map(d=>typeof d=="string"?d:d.name),a=r.length===0?Qt:r,n,i=[],s=new Set;for(let d of a){let c=await $i(d);typeof c=="string"?i.push({name:d,err:c}):(n||(n=c),n===c&&s.add(d))}if(!n)throw new Error(`no available backend found. ERR: ${i.map(d=>`[${d.name}] ${d.err}`).join(", ")}`);for(let{name:d,err:c}of i)r.includes(d)&&console.warn(`removing requested execution provider "${d}" from session options because it is not available: ${c}`);let u=t.filter(d=>s.has(typeof d=="string"?d:d.name));return[n,new Proxy(e,{get:(d,c)=>c==="executionProviders"?u:Reflect.get(d,c)})]},Bc=async()=>{let e=[];for(let r of Qt){if(typeof Xr.get(r).backend.createLoraAdapterHandler!="function")continue;let a=await $i(r);if(typeof a!="string")return a;e.push({name:r,err:a})}let t=e.length===0?"":` ERR: ${e.map(r=>`[${r.name}] ${r.err}`).join(", ")}`;throw new Error(`no available backend supports LoRA adapters.${t}`)}}),i_=Z(()=>{"use strict";Ls()}),s_=Z(()=>{"use strict";Mc="1.31.1"}),Nc=Z(()=>{"use strict";s_(),xi="warning",ot={wasm:{},webgl:{},webgpu:{},versions:{common:Mc},set logLevel(e){if(e!==void 0){if(typeof e!="string"||["verbose","info","warning","error","fatal"].indexOf(e)===-1)throw new Error(`Unsupported logging level: ${e}`);xi=e}},get logLevel(){return xi}},Object.defineProperty(ot,"logLevel",{enumerable:!0})}),o_=Z(()=>{"use strict";Nc(),Xe=ot}),Fs=Z(()=>{"use strict";Nc(),Pa=(e,t)=>{(typeof ot.trace>"u"?!ot.wasm.trace:!ot.trace)||console.timeStamp(`${e}::ORT::${t}`)},ki=(e,t)=>{let r=new Error().stack?.split(/\r\n|\r|\n/g)||[],a=!1;for(let n=0;n<r.length;n++){if(a&&!r[n].includes("TRACE_FUNC")){let i=`FUNC_${e}::${r[n].trim().split(" ")[1]}`;t&&(i+=`::${t}`),Pa("CPU",i);return}r[n].includes("TRACE_FUNC")&&(a=!0)}},$t=e=>{(typeof ot.trace>"u"?!ot.wasm.trace:!ot.trace)||ki("BEGIN",e)},mt=e=>{(typeof ot.trace>"u"?!ot.wasm.trace:!ot.trace)||ki("END",e)},fr=e=>{(typeof ot.trace>"u"?!ot.wasm.trace:!ot.trace)||console.time(`ORT::${e}`)},mr=e=>{(typeof ot.trace>"u"?!ot.wasm.trace:!ot.trace)||console.timeEnd(`ORT::${e}`)}}),Pc=Z(()=>{"use strict";Ls(),Fs(),qs=class Uc{constructor(t,r){this.backend=t,this.handler=r}static async create(t){if($t(),typeof t!="string"&&!(t instanceof Uint8Array))throw new TypeError("Unexpected argument[0]: must be 'path' or 'buffer'.");let r=await Bc(),a=await r.createLoraAdapterHandler(t);return mt(),new Uc(r,a)}async release(){return this.handler.dispose()}}}),u_=Z(()=>{"use strict";Lc=(e,t)=>{let r=typeof document<"u"?document.createElement("canvas"):new OffscreenCanvas(1,1);r.width=e.dims[3],r.height=e.dims[2];let a=r.getContext("2d");if(a!=null){let n,i;t?.tensorLayout!==void 0&&t.tensorLayout==="NHWC"?(n=e.dims[2],i=e.dims[3]):(n=e.dims[3],i=e.dims[2]);let s=t?.format!==void 0?t.format:"RGB",u=t?.norm,d,c;u===void 0||u.mean===void 0?d=[255,255,255,255]:typeof u.mean=="number"?d=[u.mean,u.mean,u.mean,u.mean]:(d=[u.mean[0],u.mean[1],u.mean[2],0],u.mean[3]!==void 0&&(d[3]=u.mean[3])),u===void 0||u.bias===void 0?c=[0,0,0,0]:typeof u.bias=="number"?c=[u.bias,u.bias,u.bias,u.bias]:(c=[u.bias[0],u.bias[1],u.bias[2],0],u.bias[3]!==void 0&&(c[3]=u.bias[3]));let m=i*n,g=0,y=m,b=m*2,v=-1;s==="RGBA"?(g=0,y=m,b=m*2,v=m*3):s==="RGB"?(g=0,y=m,b=m*2):s==="RBG"&&(g=0,b=m,y=m*2);for(let I=0;I<i;I++)for(let z=0;z<n;z++){let S=(e.data[g++]-c[0])*d[0],k=(e.data[y++]-c[1])*d[1],R=(e.data[b++]-c[2])*d[2],C=v===-1?255:(e.data[v++]-c[3])*d[3];a.fillStyle="rgba("+S+","+k+","+R+","+C+")",a.fillRect(z,I,1,1)}if("toDataURL"in r)return r.toDataURL();throw new Error("toDataURL is not supported")}else throw new Error("Can not access image data")},Fc=(e,t)=>{let r=typeof document<"u"?document.createElement("canvas").getContext("2d"):new OffscreenCanvas(1,1).getContext("2d"),a;if(r!=null){let n,i,s;t?.tensorLayout!==void 0&&t.tensorLayout==="NHWC"?(n=e.dims[2],i=e.dims[1],s=e.dims[3]):(n=e.dims[3],i=e.dims[2],s=e.dims[1]);let u=t!==void 0&&t.format!==void 0?t.format:"RGB",d=t?.norm,c,m;d===void 0||d.mean===void 0?c=[255,255,255,255]:typeof d.mean=="number"?c=[d.mean,d.mean,d.mean,d.mean]:(c=[d.mean[0],d.mean[1],d.mean[2],255],d.mean[3]!==void 0&&(c[3]=d.mean[3])),d===void 0||d.bias===void 0?m=[0,0,0,0]:typeof d.bias=="number"?m=[d.bias,d.bias,d.bias,d.bias]:(m=[d.bias[0],d.bias[1],d.bias[2],0],d.bias[3]!==void 0&&(m[3]=d.bias[3]));let g=i*n;if(t!==void 0&&(t.format!==void 0&&s===4&&t.format!=="RGBA"||s===3&&t.format!=="RGB"&&t.format!=="BGR"))throw new Error("Tensor format doesn't match input tensor dims");let y=4,b=0,v=1,I=2,z=3,S=0,k=g,R=g*2,C=-1;u==="RGBA"?(S=0,k=g,R=g*2,C=g*3):u==="RGB"?(S=0,k=g,R=g*2):u==="RBG"&&(S=0,R=g,k=g*2),a=r.createImageData(n,i);for(let D=0;D<i*n;b+=y,v+=y,I+=y,z+=y,D++)a.data[b]=(e.data[S++]-m[0])*c[0],a.data[v]=(e.data[k++]-m[1])*c[1],a.data[I]=(e.data[R++]-m[2])*c[2],a.data[z]=C===-1?255:(e.data[C++]-m[3])*c[3]}else throw new Error("Can not access image data");return a}}),l_=Z(()=>{"use strict";Ws(),gn=(e,t)=>{if(e===void 0)throw new Error("Image buffer must be defined");if(t.height===void 0||t.width===void 0)throw new Error("Image height and width must be defined");if(t.tensorLayout==="NHWC")throw new Error("NHWC Tensor layout is not supported yet");let{height:r,width:a}=t,n=t.norm??{mean:255,bias:0},i,s;typeof n.mean=="number"?i=[n.mean,n.mean,n.mean,n.mean]:i=[n.mean[0],n.mean[1],n.mean[2],n.mean[3]??255],typeof n.bias=="number"?s=[n.bias,n.bias,n.bias,n.bias]:s=[n.bias[0],n.bias[1],n.bias[2],n.bias[3]??0];let u=t.format!==void 0?t.format:"RGBA",d=t.tensorFormat!==void 0&&t.tensorFormat!==void 0?t.tensorFormat:"RGB",c=r*a,m=d==="RGBA"?new Float32Array(c*4):new Float32Array(c*3),g=4,y=0,b=1,v=2,I=3,z=0,S=c,k=c*2,R=-1;u==="RGB"&&(g=3,y=0,b=1,v=2,I=-1),d==="RGBA"?R=c*3:d==="RBG"?(z=0,k=c,S=c*2):d==="BGR"&&(k=0,S=c,z=c*2);for(let C=0;C<c;C++,y+=g,v+=g,b+=g,I+=g)m[z++]=(e[y]+s[0])/i[0],m[S++]=(e[b]+s[1])/i[1],m[k++]=(e[v]+s[2])/i[2],R!==-1&&I!==-1&&(m[R++]=(e[I]+s[3])/i[3]);return d==="RGBA"?new vt("float32",m,[1,4,r,a]):new vt("float32",m,[1,3,r,a])},qc=async(e,t)=>{let r=typeof HTMLImageElement<"u"&&e instanceof HTMLImageElement,a=typeof ImageData<"u"&&e instanceof ImageData,n=typeof ImageBitmap<"u"&&e instanceof ImageBitmap,i=typeof e=="string",s,u=t??{},d=()=>{if(typeof document<"u")return document.createElement("canvas");if(typeof OffscreenCanvas<"u")return new OffscreenCanvas(1,1);throw new Error("Canvas is not supported")},c=m=>typeof HTMLCanvasElement<"u"&&m instanceof HTMLCanvasElement||m instanceof OffscreenCanvas?m.getContext("2d"):null;if(r){let m=d();m.width=e.width,m.height=e.height;let g=c(m);if(g!=null){let y=e.height,b=e.width;if(t!==void 0&&t.resizedHeight!==void 0&&t.resizedWidth!==void 0&&(y=t.resizedHeight,b=t.resizedWidth),t!==void 0){if(u=t,t.tensorFormat!==void 0)throw new Error("Image input config format must be RGBA for HTMLImageElement");u.tensorFormat="RGBA",u.height=y,u.width=b}else u.tensorFormat="RGBA",u.height=y,u.width=b;g.drawImage(e,0,0),s=g.getImageData(0,0,b,y).data}else throw new Error("Can not access image data")}else if(a){let m,g;if(t!==void 0&&t.resizedWidth!==void 0&&t.resizedHeight!==void 0?(m=t.resizedHeight,g=t.resizedWidth):(m=e.height,g=e.width),t!==void 0&&(u=t),u.format="RGBA",u.height=m,u.width=g,t!==void 0){let y=d();y.width=g,y.height=m;let b=c(y);if(b!=null)b.putImageData(e,0,0),s=b.getImageData(0,0,g,m).data;else throw new Error("Can not access image data")}else s=e.data}else if(n){if(t===void 0)throw new Error("Please provide image config with format for Imagebitmap");let m=d();m.width=e.width,m.height=e.height;let g=c(m);if(g!=null){let y=e.height,b=e.width;return g.drawImage(e,0,0,b,y),s=g.getImageData(0,0,b,y).data,u.height=y,u.width=b,gn(s,u)}else throw new Error("Can not access image data")}else{if(i)return new Promise((m,g)=>{let y=d(),b=c(y);if(!e||!b)return g();let v=new Image;v.crossOrigin="Anonymous",v.src=e,v.onload=()=>{y.width=v.width,y.height=v.height,b.drawImage(v,0,0,y.width,y.height);let I=b.getImageData(0,0,y.width,y.height);u.height=y.height,u.width=y.width,m(gn(I.data,u))}});throw new Error("Input data provided is not supported - aborted tensor creation")}if(s!==void 0)return gn(s,u);throw new Error("Input data provided is not supported - aborted tensor creation")},Wc=(e,t)=>{let{width:r,height:a,download:n,dispose:i}=t,s=[1,a,r,4];return new vt({location:"texture",type:"float32",texture:e,dims:s,download:n,dispose:i})},Gc=(e,t)=>{let{dataType:r,dims:a,download:n,dispose:i}=t;return new vt({location:"gpu-buffer",type:r??"float32",gpuBuffer:e,dims:a,download:n,dispose:i})},Vc=(e,t)=>{let{dataType:r,dims:a,download:n,dispose:i}=t;return new vt({location:"ml-tensor",type:r??"float32",mlTensor:e,dims:a,download:n,dispose:i})},Hc=(e,t,r)=>new vt({location:"cpu-pinned",type:e,data:t,dims:r??[t.length]})}),d_=Z(()=>{"use strict";Rr=new Map([["float32",Float32Array],["uint8",Uint8Array],["int8",Int8Array],["uint16",Uint16Array],["int16",Int16Array],["int32",Int32Array],["bool",Uint8Array],["float64",Float64Array],["uint32",Uint32Array],["int4",Uint8Array],["uint4",Uint8Array]]),Oa=new Map([[Float32Array,"float32"],[Uint8Array,"uint8"],[Int8Array,"int8"],[Uint16Array,"uint16"],[Int16Array,"int16"],[Int32Array,"int32"],[Float64Array,"float64"],[Uint32Array,"uint32"]]),Si=!1,jc=()=>{if(!Si){Si=!0;let e=typeof BigInt64Array<"u"&&BigInt64Array.from,t=typeof BigUint64Array<"u"&&BigUint64Array.from,r=globalThis.Float16Array,a=typeof r<"u"&&r.from;e&&(Rr.set("int64",BigInt64Array),Oa.set(BigInt64Array,"int64")),t&&(Rr.set("uint64",BigUint64Array),Oa.set(BigUint64Array,"uint64")),a?(Rr.set("float16",r),Oa.set(r,"float16")):Rr.set("float16",Uint16Array)}}}),p_=Z(()=>{"use strict";Ws(),Kc=e=>{let t=1;for(let r=0;r<e.length;r++){let a=e[r];if(typeof a!="number"||!Number.isSafeInteger(a))throw new TypeError(`dims[${r}] must be an integer, got: ${a}`);if(a<0)throw new RangeError(`dims[${r}] must be a non-negative integer, got: ${a}`);t*=a}return t},Zc=(e,t)=>{switch(e.location){case"cpu":return new vt(e.type,e.data,t);case"cpu-pinned":return new vt({location:"cpu-pinned",data:e.data,type:e.type,dims:t});case"texture":return new vt({location:"texture",texture:e.texture,type:e.type,dims:t});case"gpu-buffer":return new vt({location:"gpu-buffer",gpuBuffer:e.gpuBuffer,type:e.type,dims:t});case"ml-tensor":return new vt({location:"ml-tensor",mlTensor:e.mlTensor,type:e.type,dims:t});default:throw new Error(`tensorReshape: tensor location ${e.location} is not supported`)}}}),Ws=Z(()=>{"use strict";u_(),l_(),d_(),p_(),vt=class{constructor(e,t,r){jc();let a,n;if(typeof e=="object"&&"location"in e)switch(this.dataLocation=e.location,a=e.type,n=e.dims,e.location){case"cpu-pinned":{let s=Rr.get(a);if(!s)throw new TypeError(`unsupported type "${a}" to create tensor from pinned buffer`);if(!(e.data instanceof s))throw new TypeError(`buffer should be of type ${s.name}`);this.cpuData=e.data;break}case"texture":{if(a!=="float32")throw new TypeError(`unsupported type "${a}" to create tensor from texture`);this.gpuTextureData=e.texture,this.downloader=e.download,this.disposer=e.dispose;break}case"gpu-buffer":{if(a!=="float32"&&a!=="float16"&&a!=="int32"&&a!=="int64"&&a!=="uint32"&&a!=="uint8"&&a!=="bool"&&a!=="uint4"&&a!=="int4")throw new TypeError(`unsupported type "${a}" to create tensor from gpu buffer`);this.gpuBufferData=e.gpuBuffer,this.downloader=e.download,this.disposer=e.dispose;break}case"ml-tensor":{if(a!=="float32"&&a!=="float16"&&a!=="int32"&&a!=="int64"&&a!=="uint32"&&a!=="uint64"&&a!=="int8"&&a!=="uint8"&&a!=="bool"&&a!=="uint4"&&a!=="int4")throw new TypeError(`unsupported type "${a}" to create tensor from MLTensor`);this.mlTensorData=e.mlTensor,this.downloader=e.download,this.disposer=e.dispose;break}default:throw new Error(`Tensor constructor: unsupported location '${this.dataLocation}'`)}else{let s,u;if(typeof e=="string")if(a=e,u=r,e==="string"){if(!Array.isArray(t))throw new TypeError("A string tensor's data must be a string array.");s=t}else{let d=Rr.get(e);if(d===void 0)throw new TypeError(`Unsupported tensor type: ${e}.`);if(Array.isArray(t)){if(e==="float16"&&d===Uint16Array||e==="uint4"||e==="int4")throw new TypeError(`Creating a ${e} tensor from number array is not supported. Please use ${d.name} as data.`);e==="uint64"||e==="int64"?s=d.from(t,BigInt):s=d.from(t)}else if(t instanceof d)s=t;else if(t instanceof Uint8ClampedArray)if(e==="uint8")s=Uint8Array.from(t);else throw new TypeError("A Uint8ClampedArray tensor's data must be type of uint8");else if(e==="float16"&&t instanceof Uint16Array&&d!==Uint16Array)s=new globalThis.Float16Array(t.buffer,t.byteOffset,t.length);else throw new TypeError(`A ${a} tensor's data must be type of ${d}`)}else if(u=t,Array.isArray(e)){if(e.length===0)throw new TypeError("Tensor type cannot be inferred from an empty array.");let d=typeof e[0];if(d==="string")a="string",s=e;else if(d==="boolean")a="bool",s=Uint8Array.from(e);else throw new TypeError(`Invalid element type of data array: ${d}.`)}else if(e instanceof Uint8ClampedArray)a="uint8",s=Uint8Array.from(e);else{let d=Oa.get(e.constructor);if(d===void 0)throw new TypeError(`Unsupported type for tensor data: ${e.constructor}.`);a=d,s=e}if(u===void 0)u=[s.length];else if(!Array.isArray(u))throw new TypeError("A tensor's dims must be a number array");n=u,this.cpuData=s,this.dataLocation="cpu"}let i=Kc(n);if(this.cpuData&&i!==this.cpuData.length&&!((a==="uint4"||a==="int4")&&Math.ceil(i/2)===this.cpuData.length))throw new Error(`Tensor's size(${i}) does not match data length(${this.cpuData.length}).`);this.type=a,this.dims=n,this.size=i}static async fromImage(e,t){return qc(e,t)}static fromTexture(e,t){return Wc(e,t)}static fromGpuBuffer(e,t){return Gc(e,t)}static fromMLTensor(e,t){return Vc(e,t)}static fromPinnedBuffer(e,t,r){return Hc(e,t,r)}toDataURL(e){return Lc(this,e)}toImageData(e){return Fc(this,e)}get data(){if(this.ensureValid(),!this.cpuData)throw new Error("The data is not on CPU. Use `getData()` to download GPU data to CPU, or use `texture` or `gpuBuffer` property to access the GPU data directly.");return this.cpuData}get location(){return this.dataLocation}get texture(){if(this.ensureValid(),!this.gpuTextureData)throw new Error("The data is not stored as a WebGL texture.");return this.gpuTextureData}get gpuBuffer(){if(this.ensureValid(),!this.gpuBufferData)throw new Error("The data is not stored as a WebGPU buffer.");return this.gpuBufferData}get mlTensor(){if(this.ensureValid(),!this.mlTensorData)throw new Error("The data is not stored as a WebNN MLTensor.");return this.mlTensorData}async getData(e){switch(this.ensureValid(),this.dataLocation){case"cpu":case"cpu-pinned":return this.data;case"texture":case"gpu-buffer":case"ml-tensor":{if(!this.downloader)throw new Error("The current tensor is not created with a specified data downloader.");if(this.isDownloading)throw new Error("The current tensor is being downloaded.");try{this.isDownloading=!0;let t=await this.downloader();return this.downloader=void 0,this.dataLocation="cpu",this.cpuData=t,e&&this.disposer&&(this.disposer(),this.disposer=void 0),t}finally{this.isDownloading=!1}}default:throw new Error(`cannot get data from location: ${this.dataLocation}`)}}dispose(){if(this.isDownloading)throw new Error("The current tensor is being downloaded.");this.disposer&&(this.disposer(),this.disposer=void 0),this.cpuData=void 0,this.gpuTextureData=void 0,this.gpuBufferData=void 0,this.mlTensorData=void 0,this.downloader=void 0,this.isDownloading=void 0,this.dataLocation="none"}ensureValid(){if(this.dataLocation==="none")throw new Error("The tensor is disposed.")}reshape(e){if(this.ensureValid(),this.downloader||this.disposer)throw new Error("Cannot reshape a tensor that owns GPU resource.");return Zc(this,e)}}}),Yc=Z(()=>{"use strict";Ws(),Ft=vt}),c_=Z(()=>{"use strict";Ls(),Pc(),Yc(),Fs(),Xc=class Qc{constructor(t,r){this.handler=t,this.backend=r}async run(t,r,a){$t(),fr("InferenceSession.run");let n={},i={};if(typeof t!="object"||t===null||t instanceof Ft||Array.isArray(t))throw new TypeError("'feeds' must be an object that use input names as keys and OnnxValue as corresponding values.");let s=!0;if(typeof r=="object"){if(r===null)throw new TypeError("Unexpected argument[1]: cannot be null.");if(r instanceof Ft)throw new TypeError("'fetches' cannot be a Tensor");if(Array.isArray(r)){if(r.length===0)throw new TypeError("'fetches' cannot be an empty array.");s=!1;for(let m of r){if(typeof m!="string")throw new TypeError("'fetches' must be a string array or an object.");if(this.outputNames.indexOf(m)===-1)throw new RangeError(`'fetches' contains invalid output name: ${m}.`);n[m]=null}if(typeof a=="object"&&a!==null)i=a;else if(typeof a<"u")throw new TypeError("'options' must be an object.")}else{let m=!1,g=Object.getOwnPropertyNames(r);for(let y of this.outputNames)if(g.indexOf(y)!==-1){let b=r[y];(b===null||b instanceof Ft)&&(m=!0,s=!1,n[y]=b)}if(m){if(typeof a=="object"&&a!==null)i=a;else if(typeof a<"u")throw new TypeError("'options' must be an object.")}else i=r}}else if(typeof r<"u")throw new TypeError("Unexpected argument[1]: must be 'fetches' or 'options'.");for(let m of this.inputNames)if(typeof t[m]>"u")throw new Error(`input '${m}' is missing in 'feeds'.`);if(s)for(let m of this.outputNames)n[m]=null;let u;if(i.activeLoraAdapters!==void 0){if(!Array.isArray(i.activeLoraAdapters))throw new TypeError("'activeLoraAdapters' must be an array.");u=i.activeLoraAdapters.map(m=>{if(!(m instanceof qs))throw new TypeError("'activeLoraAdapters' must be an array of LoraAdapter objects.");if(m.backend!==this.backend)throw new Error("LoRA adapter was created by a different backend than the session.");return m.handler})}let d=await this.handler.run(t,n,i,u),c={};for(let m in d)if(Object.hasOwnProperty.call(d,m)){let g=d[m];g instanceof Ft?c[m]=g:c[m]=new Ft(g.type,g.data,g.dims)}return mr("InferenceSession.run"),mt(),c}async release(){return this.handler.dispose()}static async create(t,r,a,n){$t(),fr("InferenceSession.create");let i,s={};if(typeof t=="string"){if(i=t,typeof r=="object"&&r!==null)s=r;else if(typeof r<"u")throw new TypeError("'options' must be an object.")}else if(t instanceof Uint8Array){if(i=t,typeof r=="object"&&r!==null)s=r;else if(typeof r<"u")throw new TypeError("'options' must be an object.")}else if(t instanceof ArrayBuffer||typeof SharedArrayBuffer<"u"&&t instanceof SharedArrayBuffer){let m=t,g=0,y=t.byteLength;if(typeof r=="object"&&r!==null)s=r;else if(typeof r=="number"){if(g=r,!Number.isSafeInteger(g))throw new RangeError("'byteOffset' must be an integer.");if(g<0||g>=m.byteLength)throw new RangeError(`'byteOffset' is out of range [0, ${m.byteLength}).`);if(y=t.byteLength-g,typeof a=="number"){if(y=a,!Number.isSafeInteger(y))throw new RangeError("'byteLength' must be an integer.");if(y<=0||g+y>m.byteLength)throw new RangeError(`'byteLength' is out of range (0, ${m.byteLength-g}].`);if(typeof n=="object"&&n!==null)s=n;else if(typeof n<"u")throw new TypeError("'options' must be an object.")}else if(typeof a<"u")throw new TypeError("'byteLength' must be a number.")}else if(typeof r<"u")throw new TypeError("'options' must be an object.");i=new Uint8Array(m,g,y)}else throw new TypeError("Unexpected argument[0]: must be 'path' or 'buffer'.");let[u,d]=await Dc(s),c=await u.createInferenceSessionHandler(i,d);return mr("InferenceSession.create"),mt(),new Qc(c,u)}startProfiling(){this.handler.startProfiling()}endProfiling(){this.handler.endProfiling()}get inputNames(){return this.handler.inputNames}get outputNames(){return this.handler.outputNames}get inputMetadata(){return this.handler.inputMetadata}get outputMetadata(){return this.handler.outputMetadata}}}),f_=Z(()=>{"use strict";c_(),Gs=Xc}),m_=Z(()=>{"use strict";Pc(),Vs=qs}),h_=Z(()=>{"use strict"}),g_=Z(()=>{"use strict"}),__=Z(()=>{"use strict"}),y_=Z(()=>{"use strict"}),Jc={};ra(Jc,{InferenceSession:()=>Gs,LoraAdapter:()=>Vs,TRACE:()=>Pa,TRACE_EVENT_BEGIN:()=>fr,TRACE_EVENT_END:()=>mr,TRACE_FUNC_BEGIN:()=>$t,TRACE_FUNC_END:()=>mt,Tensor:()=>Ft,env:()=>Xe,registerBackend:()=>Br});xt=Z(()=>{"use strict";i_(),o_(),f_(),m_(),Yc(),h_(),g_(),Fs(),__(),y_()}),Hs=Z(()=>{"use strict"}),ef={};ra(ef,{default:()=>tf});w_=Z(()=>{"use strict";pg(),Ur(),js(),Ei="ort-wasm-proxy-worker",Ti=globalThis.self?.name===Ei,Ti&&(self.onmessage=e=>{let{type:t,in:r}=e.data;try{switch(t){case"init-wasm":Ks(r.wasm).then(()=>{co(r).then(()=>{postMessage({type:t})},a=>{postMessage({type:t,err:a})})},a=>{postMessage({type:t,err:a})});break;case"init-ep":{let{epName:a,env:n}=r;fo(n,a).then(()=>{postMessage({type:t})},i=>{postMessage({type:t,err:i})});break}case"copy-from":{let{buffer:a}=r,n=Pn(a);postMessage({type:t,out:n});break}case"create":{let{model:a,options:n}=r;mo(a,n).then(i=>{postMessage({type:t,out:i})},i=>{postMessage({type:t,err:i})});break}case"release":ho(r),postMessage({type:t});break;case"run":{let{sessionId:a,inputIndices:n,inputs:i,outputIndices:s,options:u}=r;go(a,n,i,s,new Array(s.length).fill(null),u).then(d=>{d.some(c=>c[3]!=="cpu")?postMessage({type:t,err:"Proxy does not support non-cpu tensor location."}):postMessage({type:t,out:d},yo([...i,...d]))},d=>{postMessage({type:t,err:d})});break}case"end-profiling":_o(r),postMessage({type:t});break;default:}}catch(a){postMessage({type:t,err:a})}}),tf=Ti?null:e=>new Worker(e??wt,{type:"module",name:Ei})}),rf={};ra(rf,{default:()=>af});v_=Z(()=>{"use strict";af=Yu,Xu=globalThis.self?.name?.startsWith("em-pthread"),Xu&&Yu()}),js=Z(()=>{"use strict";Hs(),Ii=typeof location>"u"?void 0:location.origin,ks=Lt.url>"file:"&&Lt.url<"file;",Qu=()=>{if(ks){let e=URL;return new URL(new e("ort.bundle.min.mjs",Lt.url).href,Ii).href}return Lt.url},wt=Qu(),nf=()=>{if(wt&&!wt.startsWith("blob:"))return wt.substring(0,wt.lastIndexOf("/")+1)},_n=(e,t)=>{try{let r=t??wt;return(r?new URL(e,r):new URL(e)).origin===Ii}catch{return!1}},Ju=(e,t)=>{let r=t??wt;try{return(r?new URL(e,r):new URL(e)).href}catch{return}},el=(e,t)=>`${t??"./"}${e}`,zi=async e=>{let t=await(await fetch(e,{credentials:"same-origin"})).blob();return URL.createObjectURL(t)},tl=async e=>(await import(e)).default,Ci=(w_(),Na(ef)).default,sf=async()=>{if(!wt)throw new Error("Failed to load proxy worker: cannot determine the script source URL.");if(_n(wt))return[void 0,Ci()];let e=await zi(wt);return[e,Ci(e)]},Ai=(v_(),Na(rf)).default,of=async(e,t,r,a)=>{let n=Ai&&!(e||t);if(n)if(wt)n=_n(wt)||a&&!r;else if(a&&!r)n=!0;else throw new Error("cannot determine the script source URL.");if(n)return[void 0,Ai];{let i="ort-wasm-simd-threaded.jsep.mjs",s=e??Ju(i,t),u=r&&s&&!_n(s,t),d=u?await zi(s):s??el(i,t);return[u?d:void 0,await tl(d)]}}}),Ur=Z(()=>{"use strict";js(),yn=!1,$a=!1,Oi=!1,rl=()=>{if(typeof SharedArrayBuffer>"u")return!1;try{return typeof MessageChannel<"u"&&new MessageChannel().port1.postMessage(new SharedArrayBuffer(1)),WebAssembly.validate(new Uint8Array([0,97,115,109,1,0,0,0,1,4,1,96,0,0,3,2,1,0,5,4,1,3,1,1,10,11,1,9,0,65,0,254,16,2,0,26,11]))}catch{return!1}},al=()=>{try{return WebAssembly.validate(new Uint8Array([0,97,115,109,1,0,0,0,1,4,1,96,0,0,3,2,1,0,10,30,1,28,0,65,0,253,15,253,12,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,253,186,1,26,11]))}catch{return!1}},nl=()=>{try{return WebAssembly.validate(new Uint8Array([0,97,115,109,1,0,0,0,1,5,1,96,0,1,123,3,2,1,0,10,19,1,17,0,65,1,253,15,65,2,253,15,65,3,253,15,253,147,2,11]))}catch{return!1}},Ks=async e=>{if(yn)return Promise.resolve();if($a)throw new Error("multiple calls to 'initializeWebAssembly()' detected.");if(Oi)throw new Error("previous call to 'initializeWebAssembly()' failed.");$a=!0;let t=e.initTimeout,r=e.numThreads;if(e.simd!==!1){if(e.simd==="relaxed"){if(!nl())throw new Error("Relaxed WebAssembly SIMD is not supported in the current environment.")}else if(!al())throw new Error("WebAssembly SIMD is not supported in the current environment.")}let a=rl();r>1&&!a&&(typeof self<"u"&&!self.crossOriginIsolated&&console.warn("env.wasm.numThreads is set to "+r+", but this will not work unless you enable crossOriginIsolated mode. See https://web.dev/cross-origin-isolation-guide/ for more info."),console.warn("WebAssembly multi-threading is not supported in the current environment. Falling back to single-threading."),e.numThreads=r=1);let n=e.wasmPaths,i=typeof n=="string"?n:void 0,s=n?.mjs,u=s?.href??s,d=n?.wasm,c=d?.href??d,m=e.wasmBinary,[g,y]=await of(u,i,r>1,!!m||!!c),b=!1,v=[];if(t>0&&v.push(new Promise(I=>{setTimeout(()=>{b=!0,I()},t)})),v.push(new Promise((I,z)=>{let S={numThreads:r};if(m)S.wasmBinary=m,S.locateFile=k=>k;else if(c||i)S.locateFile=k=>c??i+k;else if(u&&u.indexOf("blob:")!==0)S.locateFile=k=>new URL(k,u).href;else if(g){let k=nf();k&&(S.locateFile=R=>k+R)}y(S).then(k=>{$a=!1,yn=!0,Ri=k,I(),g&&URL.revokeObjectURL(g)},k=>{$a=!1,Oi=!0,z(k)})})),await Promise.race(v),b)throw new Error(`WebAssembly backend initializing failed due to timeout: ${t}ms`)},Ue=()=>{if(yn&&Ri)return Ri;throw new Error("WebAssembly is not initialized yet.")}}),Zs=Z(()=>{"use strict";Ur(),Ut=(e,t)=>{let r=Ue(),a=r.lengthBytesUTF8(e)+1,n=r._malloc(a);return r.stringToUTF8(e,n,a),t.push(n),n},Rn=(e,t,r,a)=>{if(typeof e=="object"&&e!==null){if(r.has(e))throw new Error("Circular reference in options");r.add(e)}Object.entries(e).forEach(([n,i])=>{let s=t?t+n:n;if(typeof i=="object")Rn(i,s+".",r,a);else if(typeof i=="string"||typeof i=="number")a(s,i.toString());else if(typeof i=="boolean")a(s,i?"1":"0");else throw new Error(`Can't handle extra config type: ${typeof i}`)})},Pe=e=>{let t=Ue(),r=t.stackSave();try{let a=t.PTR_SIZE,n=t.stackAlloc(2*a);t._OrtGetLastError(n,n+a);let i=Number(t.getValue(n,a===4?"i32":"i64")),s=t.getValue(n+a,"*"),u=s?t.UTF8ToString(s):"";throw new Error(`${e} ERROR_CODE: ${i}, ERROR_MESSAGE: ${u}`)}finally{t.stackRestore(r)}}}),b_=Z(()=>{"use strict";Ur(),Zs(),uf=(e,t)=>{let r=Ue(),a=0,n=[],i=e||{};try{if(e?.logSeverityLevel===void 0)i.logSeverityLevel=2;else if(typeof e.logSeverityLevel!="number"||!Number.isInteger(e.logSeverityLevel)||e.logSeverityLevel<0||e.logSeverityLevel>4)throw new Error(`log severity level is not valid: ${e.logSeverityLevel}`);if(e?.logVerbosityLevel===void 0)i.logVerbosityLevel=0;else if(typeof e.logVerbosityLevel!="number"||!Number.isInteger(e.logVerbosityLevel))throw new Error(`log verbosity level is not valid: ${e.logVerbosityLevel}`);e?.terminate===void 0&&(i.terminate=!1);let s=0;e?.tag!==void 0&&(s=Ut(e.tag,n)),a=r._OrtCreateRunOptions(i.logSeverityLevel,i.logVerbosityLevel,!!i.terminate,s),a===0&&Pe("Can't create run options."),e?.extra!==void 0&&Rn(e.extra,"",new WeakSet,(u,d)=>{let c=Ut(u,n),m=Ut(d,n);r._OrtAddRunConfigEntry(a,c,m)!==0&&Pe(`Can't set a run config entry: ${u} - ${d}.`)});for(let u of t)r._OrtRunOptionsAddActiveLoraAdapter(a,u)!==0&&Pe("Can't add an active LoRA adapter.");return[a,n]}catch(s){throw a!==0&&r._OrtReleaseRunOptions(a),n.forEach(u=>r._free(u)),s}}}),$_=Z(()=>{"use strict";Ur(),Zs(),il=e=>{switch(e){case"disabled":return 0;case"basic":return 1;case"extended":return 2;case"layout":return 3;case"all":return 99;default:throw new Error(`unsupported graph optimization level: ${e}`)}},sl=e=>{switch(e){case"sequential":return 0;case"parallel":return 1;default:throw new Error(`unsupported execution mode: ${e}`)}},ol=e=>{e.extra||(e.extra={}),e.extra.session||(e.extra.session={});let t=e.extra.session;t.use_ort_model_bytes_directly||(t.use_ort_model_bytes_directly="1"),e.executionProviders&&e.executionProviders.some(r=>(typeof r=="string"?r:r.name)==="webgpu")&&(e.enableMemPattern=!1)},Er=(e,t,r,a)=>{let n=Ut(t,a),i=Ut(r,a);Ue()._OrtAddSessionConfigEntry(e,n,i)!==0&&Pe(`Can't set a session config entry: ${t} - ${r}.`)},ul=async(e,t,r)=>{let a=t.executionProviders;for(let n of a){let i=typeof n=="string"?n:n.name,s=[],u;switch(i){case"webnn":if(i="WEBNN",Er(e,"session.disable_quant_qdq","1",r),Er(e,"session.disable_qdq_constant_folding","1",r),typeof n!="string"){let y=n?.deviceType;y&&Er(e,"deviceType",y,r)}break;case"webgpu":if(i="JS",typeof n!="string"){let y=n;if(y?.preferredLayout){if(y.preferredLayout!=="NCHW"&&y.preferredLayout!=="NHWC")throw new Error(`preferredLayout must be either 'NCHW' or 'NHWC': ${y.preferredLayout}`);Er(e,"preferredLayout",y.preferredLayout,r)}}break;case"wasm":case"cpu":continue;default:throw new Error(`not supported execution provider: ${i}`)}let d=s.length,c=0,m=0;if(d>0){c=Ue()._malloc(d*Ue().PTR_SIZE),r.push(c),m=Ue()._malloc(d*Ue().PTR_SIZE),r.push(m);for(let y=0;y<d;y++)Ue().setValue(c+y*Ue().PTR_SIZE,s[y][0],"*"),Ue().setValue(m+y*Ue().PTR_SIZE,s[y][1],"*")}let g;if(u!==void 0){let y=Ue()._malloc(Ue().PTR_SIZE);r.push(y),Ue().setValue(y,u[0],"*"),g=await Ue()._OrtAppendExecutionProviderV2(e,y,1,c,m,d)}else{let y=Ut(i,r);g=await Ue()._OrtAppendExecutionProvider(e,y,c,m,d)}g!==0&&Pe(`Can't append execution provider: ${i}.`)}},lf=async e=>{let t=Ue(),r=0,a=[],n=e||{};ol(n);try{let i=il(n.graphOptimizationLevel??"all"),s=sl(n.executionMode??"sequential"),u=typeof n.logId=="string"?Ut(n.logId,a):0,d=n.logSeverityLevel??2;if(!Number.isInteger(d)||d<0||d>4)throw new Error(`log severity level is not valid: ${d}`);let c=n.logVerbosityLevel??0;if(!Number.isInteger(c)||c<0||c>4)throw new Error(`log verbosity level is not valid: ${c}`);let m=typeof n.optimizedModelFilePath=="string"?Ut(n.optimizedModelFilePath,a):0;if(r=t._OrtCreateSessionOptions(i,!!n.enableCpuMemArena,!!n.enableMemPattern,s,!!n.enableProfiling,0,u,d,c,m),r===0&&Pe("Can't create session options."),n.executionProviders&&await ul(r,n,a),n.enableGraphCapture!==void 0){if(typeof n.enableGraphCapture!="boolean")throw new Error(`enableGraphCapture must be a boolean value: ${n.enableGraphCapture}`);Er(r,"enableGraphCapture",n.enableGraphCapture.toString(),a)}if(n.freeDimensionOverrides)for(let[g,y]of Object.entries(n.freeDimensionOverrides)){if(typeof g!="string")throw new Error(`free dimension override name must be a string: ${g}`);if(typeof y!="number"||!Number.isInteger(y)||y<0)throw new Error(`free dimension override value must be a non-negative integer: ${y}`);let b=Ut(g,a);t._OrtAddFreeDimensionOverride(r,b,y)!==0&&Pe(`Can't set a free dimension override: ${g} - ${y}.`)}return n.extra!==void 0&&Rn(n.extra,"",new WeakSet,(g,y)=>{Er(r,g,y,a)}),[r,a]}catch(i){throw r!==0&&t._OrtReleaseSessionOptions(r)!==0&&Pe("Can't release session options."),a.forEach(s=>t._free(s)),i}}}),ge=Z(()=>{"use strict";Or=e=>{switch(e){case"int8":return 3;case"uint8":return 2;case"bool":return 9;case"int16":return 5;case"uint16":return 4;case"int32":return 6;case"uint32":return 12;case"float16":return 10;case"float32":return 1;case"float64":return 11;case"string":return 8;case"int64":return 7;case"uint64":return 13;case"int4":return 22;case"uint4":return 21;default:throw new Error(`unsupported data type: ${e}`)}},tr=e=>{switch(e){case 3:return"int8";case 2:return"uint8";case 9:return"bool";case 5:return"int16";case 4:return"uint16";case 6:return"int32";case 12:return"uint32";case 10:return"float16";case 1:return"float32";case 11:return"float64";case 8:return"string";case 7:return"int64";case 13:return"uint64";case 22:return"int4";case 21:return"uint4";default:throw new Error(`unsupported data type: ${e}`)}},Dr=(e,t)=>{let r=[-1,4,1,1,2,2,4,8,-1,1,2,8,4,8,-1,-1,-1,-1,-1,-1,-1,.5,.5][e],a=typeof t=="number"?t:t.reduce((n,i)=>n*i,1);return r>0?Math.ceil(a*r):void 0},Un=e=>{switch(e){case"float16":return typeof Float16Array<"u"?Float16Array:Uint16Array;case"float32":return Float32Array;case"uint8":return Uint8Array;case"int8":return Int8Array;case"uint16":return Uint16Array;case"int16":return Int16Array;case"int32":return Int32Array;case"bool":return Uint8Array;case"float64":return Float64Array;case"uint32":return Uint32Array;case"int64":return BigInt64Array;case"uint64":return BigUint64Array;default:throw new Error(`unsupported type: ${e}`)}},On=e=>{switch(e){case"verbose":return 0;case"info":return 1;case"warning":return 2;case"error":return 3;case"fatal":return 4;default:throw new Error(`unsupported logging level: ${e}`)}},Ys=e=>e==="float32"||e==="float16"||e==="int32"||e==="int64"||e==="uint32"||e==="uint8"||e==="bool"||e==="uint4"||e==="int4",Xs=e=>e==="float32"||e==="float16"||e==="int32"||e==="int64"||e==="uint32"||e==="uint64"||e==="int8"||e==="uint8"||e==="bool"||e==="uint4"||e==="int4",Ss=e=>{switch(e){case"none":return 0;case"cpu":return 1;case"cpu-pinned":return 2;case"texture":return 3;case"gpu-buffer":return 4;case"ml-tensor":return 5;default:throw new Error(`unsupported data location: ${e}`)}}}),Qs=Z(()=>{"use strict";Hs(),Ln=async e=>{if(typeof e=="string"){let t=await fetch(e);if(!t.ok)throw new Error(`failed to load external data file: ${e}`);let r=t.headers.get("Content-Length"),a=r?parseInt(r,10):0;if(a<1073741824)return new Uint8Array(await t.arrayBuffer());{if(!t.body)throw new Error(`failed to load external data file: ${e}, no response body.`);let n=t.body.getReader(),i;try{i=new ArrayBuffer(a)}catch(u){if(u instanceof RangeError){let d=Math.ceil(a/65536);i=new WebAssembly.Memory({initial:d,maximum:d}).buffer}else throw u}let s=0;for(;;){let{done:u,value:d}=await n.read();if(u)break;let c=d.byteLength;new Uint8Array(i,s,c).set(d),s+=c}return new Uint8Array(i,0,a)}}else return e instanceof Blob?new Uint8Array(await e.arrayBuffer()):e instanceof Uint8Array?e:new Uint8Array(e)}}),rr=Z(()=>{"use strict";ge(),ll=["V","I","W","E","F"],dl=(e,t)=>{console.log(`[${ll[e]},${new Date().toISOString()}]${t}`)},Js=(e,t)=>{pl=e,cl=t},fl=(e,t)=>{let r=On(e),a=On(pl);r>=a&&dl(r,typeof t=="function"?t():t)},De=(...e)=>{cl&&fl(...e)}}),ve=Z(()=>{"use strict";ml=class{static calcMatMulShape(e,t){return e[1]!==t[0]?void 0:[e[0],t[1]]}},ea=class{static calcShape(e,t,r=!1){let a=e.length,n=t.length;if(a===0)return t;if(n===0)return e;let i=Math.max(e.length,t.length),s=new Array(i);if(r){if(a<2||n<2)return;let u=ml.calcMatMulShape([e[a-2],e[a-1]],[t[n-2],t[n-1]]);if(u===void 0)return;[s[i-2],s[i-1]]=u}for(let u=r?3:1;u<=i;u++){let d=a-u<0?1:e[a-u],c=n-u<0?1:t[n-u];if(d!==c&&d>1&&c>1)return;let m=Math.max(d,c);if(d&&c)s[i-u]=Math.max(d,c);else{if(m>1)return;s[i-u]=0}}return s}static isValidBroadcast(e,t){let r=e.length,a=t.length;if(r>a)return!1;for(let n=1;n<=r;n++)if(e[r-n]!==1&&e[r-n]!==t[a-n])return!1;return!0}},q=class Cn{static size(t){return Cn.getSizeFromDimensionRange(t,0,t.length)}static convertShape(t,r=4){let a=t.length;if(a===0)return[];let n=new Array(a),i=a-1;for(;i>=0;){if(t[i]%r===0){n[i]=t[i]/r;break}if(r%t[i]!==0)throw new Error("cannot convert shape");n[i]=1,r/=t[i],i--}for(i--;i>=0;i--)n[i]=t[i];return n}static sizeFromDimension(t,r){if(r<0||r>t.length)throw new Error(`invalid dimension of ${r} for sizeFromDimension as Tensor has ${t.length} dimensions.`);return Cn.getSizeFromDimensionRange(t,r,t.length)}static sizeToDimension(t,r){if(r<0||r>t.length)throw new Error(`invalid dimension of ${r} for sizeToDimension as Tensor has ${t.length} dimensions.`);return Cn.getSizeFromDimensionRange(t,0,r)}static getSizeFromDimensionRange(t,r,a){let n=1;for(let i=r;i<a;i++){if(t[i]<0)throw new Error("cannot get valid size from specified dimension range. Most likely the range contains negative values in them.");n*=Number(t[i])}return n}static computeStrides(t){let r=t.length;if(r===0)return[];if(r===1)return[1];let a=new Array(r);a[r-1]=1,a[r-2]=t[r-1];for(let n=r-3;n>=0;--n)a[n]=a[n+1]*t[n+1];return a}static normalizeAxis(t,r){if(t<-r&&t>=r)throw new Error("unsupported axis for this operation.");return t<0?t+r:t}static normalizeAxes(t,r){return t.map(a=>this.normalizeAxis(a,r??t.length))}static sortBasedOnPerm(t,r){return r?r.map(a=>t[a]):t.slice().reverse()}static padShape(t,r){let a=t.length;return t.map((n,i)=>n+r[i]+r[i+a])}static areEqual(t,r){return t.length!==r.length?!1:t.every((a,n)=>a===r[n])}},Dn=class cr{static adjustPoolAttributes(t,r,a,n,i,s){if(!t&&a.length!==r.length-2)throw new Error("length of specified kernel shapes should be 2 less than length of input dimensions");if(t)for(let u=0;u<r.length-2;u++)u>=a.length?a.push(r[u+2]):a[u]=r[u+2];for(let u=0;u<a.length;u++)if(u<n.length){if(n[u]<0)throw new Error("strides should be greater than or equal to 1")}else n.push(1);for(let u=0;u<a.length;u++)if(u<i.length){if(i[u]<0)throw new Error("dilations should be greater than or equal to 1")}else i.push(1);for(let u=0;u<a.length*2;u++)if(u<s.length){if(s[u]<0)throw new Error("pad should be greater than or equal to 1")}else s.push(0);for(let u=0;u<a.length;u++){if(a[u]<=0)throw new Error("kernel shapes need to be greater than 0");if(s[u]>=a[u]||s[u+a.length]>=a[u])throw new Error("pads should be smaller than kernel")}}static adjustPadsBasedOnAutoPad(t,r,a,n,i,s,u){if(u){if(i.length!==2*(t.length-2))throw new Error("length of pads should be twice the length of data dimensions");if(r.length!==t.length-2)throw new Error("length of strides should be the length of data dimensions");if(n.length!==t.length-2)throw new Error("length of kernel shapes should be the length of data dimensions");for(let d=0;d<t.length-2;d++)cr.adjustPadAndReturnShape(t[d+(s?1:2)],r[d],a[d],n[d],i,d,d+t.length-2,u)}}static computePoolOutputShape(t,r,a,n,i,s,u,d=0){if(r.length<=0)throw new Error("input shape must be of size greater than 0");let c=[r[0],r[1]];return cr.computeShapeHelper(t,r,c,a,n,i,s,u,d),c}static computeConvOutputShape(t,r,a,n,i,s,u){if(t.length<=0||r.length<=0)throw new Error("invalid input tensor dims or invalid filter tensor dims");let d=[t[0],r[0]];return cr.computeShapeHelper(!1,t,d,a,n,i,s,u),d}static computeShapeHelper(t,r,a,n,i,s,u,d,c=0){if(t)for(let m=0;m<r.length-2;m++)a.push(1);else for(let m=0;m<r.length-2;m++)a.push(cr.adjustPadAndReturnShape(r[m+2],n[m],i[m],s[m],u,m,m+r.length-2,d,c))}static computeOutputSize(t,r,a,n,i){let s=Math.floor(t/r)+1;return i===1&&(s=Math.ceil(t/r)+1,(s-1)*r>=a+n&&(s-=1)),s}static adjustPadAndReturnShape(t,r,a,n,i,s,u,d,c=0){let m=a*(n-1)+1;if(d&&d!=="NOTSET")switch(d){case"VALID":return i[s]=0,i[u]=0,cr.computeOutputSize(t-m,r,t,0,c);case"SAME_LOWER":case"SAME_UPPER":if(a!==1)throw new Error("Dilation not supported for SAME_UPPER or SAME_LOWER");{let g=(Math.floor((t+r-1)/r)-1)*r+n-t;return i[s]=Math.floor(d==="SAME_LOWER"?(g+1)/2:g/2),i[u]=g-i[s],cr.computeOutputSize(t+i[s]+i[u]-m,r,t,i[s],c)}default:throw new Error("Unsupported AutoPad type")}else return cr.computeOutputSize(t+i[s]+i[u]-m,r,t,i[s],c)}},df=class{static getShapeOfGemmResult(e,t,r,a,n){if(e.length!==2||r.length!==2)throw new Error("shape need to be of size 2");let i,s,u;t?(i=e[1],s=e[0]):(i=e[0],s=e[1]);let d=-1;if(a?(u=r[0],d=1):(u=r[1],d=0),r[d]!==s)throw new Error("dimension mismatch");if(i<=0||u<=0||s<=0)throw new Error("invalid shape specified");if(n&&!ea.isValidBroadcast(n,[i,u]))throw new Error("gemm: invalid bias shape for broadcast");return[i,u,s]}},pf=-34028234663852886e22,cf=34028234663852886e22}),ff=Z(()=>{"use strict";ge(),eo=(e,t)=>new(Un(t))(e)}),x_=Z(()=>{"use strict";ge(),rr(),Di=new Map([["float32",32],["float16",16],["int32",32],["uint32",32],["int64",64],["uint64",64],["int8",8],["uint8",8],["int4",4],["uint4",4]]),hl=(e,t)=>{if(t==="int32")return e;let r=Di.get(t);if(!r)throw new Error(`WebNN backend does not support data type: ${t}`);let a=r/8;if(e.byteLength%a!==0)throw new Error(`Invalid Uint8Array length - must be a multiple of ${a}.`);let n=e.byteLength/a,i=new(Un(t))(e.buffer,e.byteOffset,n);switch(t){case"int64":case"uint64":{let s=new Int32Array(n);for(let u=0;u<n;u++){let d=i[u];if(d>2147483647n||d<-2147483648n)throw new Error("Can not convert int64 data to int32 - value out of range.");s[u]=Number(d)}return new Uint8Array(s.buffer)}case"int8":case"uint8":case"uint32":{if(t==="uint32"&&i.some(u=>u>2147483647))throw new Error("Can not convert uint32 data to int32 - value out of range.");let s=Int32Array.from(i,Number);return new Uint8Array(s.buffer)}default:throw new Error(`Unsupported data conversion from ${t} to 'int32'`)}},Bi=(e,t)=>{if(t==="int32")return e;if(e.byteLength%4!==0)throw new Error("Invalid Uint8Array length - must be a multiple of 4 (int32).");let r=e.byteLength/4,a=new Int32Array(e.buffer,e.byteOffset,r);switch(t){case"int64":{let n=BigInt64Array.from(a,BigInt);return new Uint8Array(n.buffer)}case"uint64":{if(a.some(i=>i<0))throw new Error("Can not convert int32 data to uin64 - negative value found.");let n=BigUint64Array.from(a,BigInt);return new Uint8Array(n.buffer)}case"int8":{if(a.some(i=>i<-128||i>127))throw new Error("Can not convert int32 data to int8 - value out of range.");let n=Int8Array.from(a,Number);return new Uint8Array(n.buffer)}case"uint8":{if(a.some(n=>n<0||n>255))throw new Error("Can not convert int32 data to uint8 - value out of range.");return Uint8Array.from(a,Number)}case"uint32":{if(a.some(i=>i<0))throw new Error("Can not convert int32 data to uint32 - negative value found.");let n=Uint32Array.from(a,Number);return new Uint8Array(n.buffer)}default:throw new Error(`Unsupported data conversion from 'int32' to ${t}`)}},gl=1,Mi=()=>gl++,_l=new Map([["int8","int32"],["uint8","int32"],["uint32","int32"],["int64","int32"]]),Ni=(e,t)=>{let r=Di.get(e);if(!r)throw new Error(`WebNN backend does not support data type: ${e}`);return t.length>0?Math.ceil(t.reduce((a,n)=>a*n)*r/8):0},Pi=class{constructor(e){this.isDataConverted=!1;let{sessionId:t,context:r,tensor:a,dataType:n,shape:i,fallbackDataType:s}=e;this.sessionId=t,this.mlContext=r,this.mlTensor=a,this.dataType=n,this.tensorShape=i,this.fallbackDataType=s}get tensor(){return this.mlTensor}get type(){return this.dataType}get fallbackType(){return this.fallbackDataType}get shape(){return this.tensorShape}get byteLength(){return Ni(this.dataType,this.tensorShape)}destroy(){De("verbose",()=>"[WebNN] TensorWrapper.destroy"),this.mlTensor.destroy()}write(e){this.mlContext.writeTensor(this.mlTensor,e)}async read(e){if(this.fallbackDataType){let t=await this.mlContext.readTensor(this.mlTensor),r=Bi(new Uint8Array(t),this.dataType);if(e){(e instanceof ArrayBuffer?new Uint8Array(e):new Uint8Array(e.buffer,e.byteOffset,e.byteLength)).set(r);return}else return new Uint8Array(r).buffer}else return e?this.mlContext.readTensor(this.mlTensor,e):this.mlContext.readTensor(this.mlTensor)}canReuseTensor(e,t,r){return this.mlContext===e&&this.dataType===t&&this.tensorShape.length===r.length&&this.tensorShape.every((a,n)=>a===r[n])}setIsDataConverted(e){this.isDataConverted=e}},Ui=class{constructor(e,t){this.tensorManager=e,this.wrapper=t}get tensorWrapper(){return this.wrapper}releaseTensor(){this.tensorWrapper&&(this.tensorManager.releaseTensor(this.tensorWrapper),this.wrapper=void 0)}async ensureTensor(e,t,r,a){let n=this.tensorManager.getMLContext(e),i=this.tensorManager.getMLOpSupportLimits(e),s;if(!i?.input.dataTypes.includes(t)){if(s=_l.get(t),!s||!i?.input.dataTypes.includes(s))throw new Error(`WebNN backend does not support data type: ${t}`);De("verbose",()=>`[WebNN] TensorIdTracker.ensureTensor: fallback dataType from ${t} to ${s}`)}if(this.wrapper){if(this.wrapper.canReuseTensor(n,t,r))return this.wrapper.tensor;if(a){if(this.wrapper.byteLength!==Ni(t,r))throw new Error("Unable to copy data to tensor with different size.");this.activeUpload=new Uint8Array(await this.wrapper.read())}this.tensorManager.releaseTensor(this.wrapper)}let u=typeof MLTensorUsage>"u"?void 0:MLTensorUsage.READ|MLTensorUsage.WRITE;return this.wrapper=await this.tensorManager.getCachedTensor(e,t,r,u,!0,!0,s),a&&this.activeUpload&&(this.wrapper.write(this.activeUpload),this.activeUpload=void 0),this.wrapper.tensor}upload(e){let t=e;if(this.wrapper){if(this.wrapper.fallbackType)if(this.wrapper.fallbackType==="int32")t=hl(e,this.wrapper.type),this.wrapper.setIsDataConverted(!0);else throw new Error(`Unsupported fallback data type: ${this.wrapper.fallbackType}`);if(e.byteLength===this.wrapper.byteLength){this.wrapper.write(t);return}else De("verbose",()=>"Data size does not match tensor size. Releasing tensor."),this.releaseTensor()}this.activeUpload?this.activeUpload.set(t):this.activeUpload=new Uint8Array(t)}async download(e){if(this.activeUpload){let t=this.wrapper?.isDataConverted?Bi(this.activeUpload,this.wrapper?.type):this.activeUpload;if(e){e instanceof ArrayBuffer?new Uint8Array(e).set(t):new Uint8Array(e.buffer,e.byteOffset,e.byteLength).set(t);return}else return t.buffer}if(!this.wrapper)throw new Error("Tensor has not been created.");return e?this.wrapper.read(e):this.wrapper.read()}},yl=class{constructor(e){this.backend=e,this.tensorTrackersById=new Map,this.freeTensors=[],this.externalTensors=new Set}getMLContext(e){let t=this.backend.getMLContext(e);if(!t)throw new Error("MLContext not found for session.");return t}getMLOpSupportLimits(e){return this.backend.getMLOpSupportLimits(e)}reserveTensorId(){let e=Mi();return this.tensorTrackersById.set(e,new Ui(this)),e}releaseTensorId(e){let t=this.tensorTrackersById.get(e);t&&(this.tensorTrackersById.delete(e),t.tensorWrapper&&this.releaseTensor(t.tensorWrapper))}async ensureTensor(e,t,r,a,n){De("verbose",()=>`[WebNN] TensorManager.ensureTensor {tensorId: ${t}, dataType: ${r}, shape: ${a}, copyOld: ${n}}`);let i=this.tensorTrackersById.get(t);if(!i)throw new Error("Tensor not found.");return i.ensureTensor(e,r,a,n)}upload(e,t){let r=this.tensorTrackersById.get(e);if(!r)throw new Error("Tensor not found.");r.upload(t)}async download(e,t){De("verbose",()=>`[WebNN] TensorManager.download {tensorId: ${e}, dstBuffer: ${t?.byteLength}}`);let r=this.tensorTrackersById.get(e);if(!r)throw new Error("Tensor not found.");return r.download(t)}releaseTensorsForSession(e){for(let t of this.freeTensors)t.sessionId===e&&t.destroy();this.freeTensors=this.freeTensors.filter(t=>t.sessionId!==e)}registerTensor(e,t,r,a){let n=this.getMLContext(e),i=Mi(),s=new Pi({sessionId:e,context:n,tensor:t,dataType:r,shape:a});return this.tensorTrackersById.set(i,new Ui(this,s)),this.externalTensors.add(s),i}async getCachedTensor(e,t,r,a,n,i,s){let u=this.getMLContext(e);for(let[c,m]of this.freeTensors.entries())if(m.canReuseTensor(u,t,r)){De("verbose",()=>`[WebNN] Reusing tensor {dataType: ${t}, ${s?`fallbackDataType: ${s},`:""} shape: ${r}`);let g=this.freeTensors.splice(c,1)[0];return g.sessionId=e,g}De("verbose",()=>`[WebNN] MLContext.createTensor {dataType: ${t}, ${s?`fallbackDataType: ${s},`:""} shape: ${r}}`);let d=await u.createTensor({dataType:s??t,shape:r,dimensions:r,usage:a,writable:n,readable:i});return new Pi({sessionId:e,context:u,tensor:d,dataType:t,shape:r,fallbackDataType:s})}releaseTensor(e){this.externalTensors.has(e)&&this.externalTensors.delete(e),this.freeTensors.push(e)}},mf=(...e)=>new yl(...e)}),k_=Z(()=>{"use strict";ge(),Ur(),ff(),x_(),rr(),xa=new Map([[1,"float32"],[10,"float16"],[6,"int32"],[12,"uint32"],[7,"int64"],[13,"uint64"],[22,"int4"],[21,"uint4"],[3,"int8"],[2,"uint8"],[9,"uint8"]]),wl=(e,t)=>{if(e===t)return!0;if(e===void 0||t===void 0)return!1;let r=Object.keys(e).sort(),a=Object.keys(t).sort();return r.length===a.length&&r.every((n,i)=>n===a[i]&&e[n]===t[n])},hf=class{constructor(e){this.tensorManager=mf(this),this.mlContextBySessionId=new Map,this.sessionIdsByMLContext=new Map,this.mlContextCache=[],this.sessionGraphInputs=new Map,this.sessionGraphOutputs=new Map,this.temporaryGraphInputs=[],this.temporaryGraphOutputs=[],this.temporarySessionTensorIds=new Map,this.mlOpSupportLimitsBySessionId=new Map,Js(e.logLevel,!!e.debug)}get currentSessionId(){if(this.activeSessionId===void 0)throw new Error("No active session");return this.activeSessionId}onRunStart(e){De("verbose",()=>`[WebNN] onRunStart {sessionId: ${e}}`),this.activeSessionId=e}onRunEnd(e){De("verbose",()=>`[WebNN] onRunEnd {sessionId: ${e}}`);let t=this.temporarySessionTensorIds.get(e);if(t){for(let r of t)De("verbose",()=>`[WebNN] releasing temporary tensor {tensorId: ${r}}`),this.tensorManager.releaseTensorId(r);this.temporarySessionTensorIds.delete(e),this.activeSessionId=void 0}}async createMLContext(e){if(e instanceof GPUDevice){let r=this.mlContextCache.findIndex(a=>a.gpuDevice===e);if(r!==-1)return this.mlContextCache[r].mlContext;{let a=await navigator.ml.createContext(e);return this.mlContextCache.push({gpuDevice:e,mlContext:a}),a}}else if(e===void 0){let r=this.mlContextCache.findIndex(a=>a.options===void 0&&a.gpuDevice===void 0);if(r!==-1)return this.mlContextCache[r].mlContext;{let a=await navigator.ml.createContext();return this.mlContextCache.push({mlContext:a}),a}}let t=this.mlContextCache.findIndex(r=>wl(r.options,e));if(t!==-1)return this.mlContextCache[t].mlContext;{let r=await navigator.ml.createContext(e);return this.mlContextCache.push({options:e,mlContext:r}),r}}registerMLContext(e,t){this.mlContextBySessionId.set(e,t);let r=this.sessionIdsByMLContext.get(t);r||(r=new Set,this.sessionIdsByMLContext.set(t,r)),r.add(e),this.mlOpSupportLimitsBySessionId.has(e)||this.mlOpSupportLimitsBySessionId.set(e,t.opSupportLimits()),this.temporaryGraphInputs.length>0&&(this.sessionGraphInputs.set(e,this.temporaryGraphInputs),this.temporaryGraphInputs=[]),this.temporaryGraphOutputs.length>0&&(this.sessionGraphOutputs.set(e,this.temporaryGraphOutputs),this.temporaryGraphOutputs=[])}onReleaseSession(e){this.sessionGraphInputs.delete(e),this.sessionGraphOutputs.delete(e);let t=this.mlContextBySessionId.get(e);if(!t)return;this.tensorManager.releaseTensorsForSession(e),this.mlContextBySessionId.delete(e),this.mlOpSupportLimitsBySessionId.delete(e);let r=this.sessionIdsByMLContext.get(t);if(r.delete(e),r.size===0){this.sessionIdsByMLContext.delete(t);let a=this.mlContextCache.findIndex(n=>n.mlContext===t);a!==-1&&this.mlContextCache.splice(a,1)}}getMLContext(e){return this.mlContextBySessionId.get(e)}getMLOpSupportLimits(e){return this.mlOpSupportLimitsBySessionId.get(e)}reserveTensorId(){return this.tensorManager.reserveTensorId()}releaseTensorId(e){De("verbose",()=>`[WebNN] releaseTensorId {tensorId: ${e}}`),this.tensorManager.releaseTensorId(e)}async ensureTensor(e,t,r,a,n){let i=xa.get(r);if(!i)throw new Error(`Unsupported ONNX data type: ${r}`);return this.tensorManager.ensureTensor(e??this.currentSessionId,t,i,a,n)}async createTemporaryTensor(e,t,r){De("verbose",()=>`[WebNN] createTemporaryTensor {onnxDataType: ${t}, shape: ${r}}`);let a=xa.get(t);if(!a)throw new Error(`Unsupported ONNX data type: ${t}`);let n=this.tensorManager.reserveTensorId();await this.tensorManager.ensureTensor(e,n,a,r,!1);let i=this.temporarySessionTensorIds.get(e);return i?i.push(n):this.temporarySessionTensorIds.set(e,[n]),n}uploadTensor(e,t){if(!Ue().shouldTransferToMLTensor)throw new Error("Trying to upload to a MLTensor while shouldTransferToMLTensor is false");De("verbose",()=>`[WebNN] uploadTensor {tensorId: ${e}, data: ${t.byteLength}}`),this.tensorManager.upload(e,t)}async downloadTensor(e,t){return this.tensorManager.download(e,t)}createMLTensorDownloader(e,t){return async()=>{let r=await this.tensorManager.download(e);return eo(r,t)}}registerMLTensor(e,t,r,a){let n=xa.get(r);if(!n)throw new Error(`Unsupported ONNX data type: ${r}`);let i=this.tensorManager.registerTensor(e,t,n,a);return De("verbose",()=>`[WebNN] registerMLTensor {tensor: ${t}, dataType: ${n}, dimensions: ${a}} -> {tensorId: ${i}}`),i}registerGraphInput(e){this.temporaryGraphInputs.push(e)}registerGraphOutput(e){this.temporaryGraphOutputs.push(e)}isGraphInput(e,t){let r=this.sessionGraphInputs.get(e);return r?r.includes(t):!1}isGraphOutput(e,t){let r=this.sessionGraphOutputs.get(e);return r?r.includes(t):!1}isGraphInputOutputTypeSupported(e,t,r=!0){let a=xa.get(Or(t)),n=this.mlOpSupportLimitsBySessionId.get(e);return typeof a>"u"?!1:r?!!n?.input.dataTypes.includes(a):!!n?.output.dataTypes.includes(a)}flush(){}}}),to=Z(()=>{"use strict"}),S_=Z(()=>{"use strict";rr(),to(),Li=new Map([[64,250],[128,200],[256,200],[512,200],[2048,230],[4096,200],[8192,50],[16384,50],[32768,50],[65536,50],[131072,50],[262144,50],[524288,50],[1048576,50],[2097152,30],[4194304,20],[8388608,10],[12582912,10],[16777216,10],[26214400,15],[33554432,22],[44236800,2],[58982400,6],[67108864,6],[134217728,6],[167772160,6]]),wn=[],vn=e=>Math.ceil(Number(e)/16)*16,vl=e=>{for(let t=0;t<wn.length;t++){let r=wn[t];if(e<=r)return r}return Math.ceil(e/16)*16},bl=1,Fi=()=>bl++,Es=async(e,t,r,a)=>{let n=vn(r),i=e.device.createBuffer({size:n,usage:GPUBufferUsage.COPY_DST|GPUBufferUsage.MAP_READ});try{let s=e.getCommandEncoder();e.endComputePass(),s.copyBufferToBuffer(t,0,i,0,n),e.flush(),await i.mapAsync(GPUMapMode.READ);let u=i.getMappedRange();if(a){let d=a();return d.set(new Uint8Array(u,0,r)),d}else return new Uint8Array(u.slice(0,r))}finally{i.destroy()}},$l=class{constructor(e){this.backend=e,this.storageCache=new Map,this.freeBuffers=new Map,this.freeUniformBuffers=new Map,this.buffersPending=[],this.capturedPendingBuffers=new Map;for(let[t]of Li)wn.push(t),this.freeBuffers.set(t,[]),this.freeUniformBuffers.set(t,[]);this.sessionCount=0}upload(e,t){let r=t.buffer,a=t.byteOffset,n=t.byteLength,i=vn(n),s=this.storageCache.get(e);if(!s)throw new Error("gpu data for uploading does not exist");if(Number(s.originalSize)!==n)throw new Error(`inconsistent data size. gpu data size=${s.originalSize}, data size=${n}`);if(i===n&&a%4===0)this.backend.device.queue.writeBuffer(s.gpuData.buffer,0,r,a,n);else{let u=new Uint8Array(i);u.set(t),this.backend.device.queue.writeBuffer(s.gpuData.buffer,0,u,0,i)}De("verbose",()=>`[WebGPU] GpuDataManager.upload(id=${e})`)}memcpy(e,t){let r=this.storageCache.get(e);if(!r)throw new Error("source gpu data for memcpy does not exist");let a=this.storageCache.get(t);if(!a)throw new Error("destination gpu data for memcpy does not exist");if(r.originalSize!==a.originalSize)throw new Error("inconsistent source and destination gpu data size");let n=vn(r.originalSize),i=this.backend.getCommandEncoder();this.backend.endComputePass(),i.copyBufferToBuffer(r.gpuData.buffer,0,a.gpuData.buffer,0,n)}registerExternalBuffer(e,t,r){let a;if(r){if(a=r[0],e===r[1])return De("verbose",()=>`[WebGPU] GpuDataManager.registerExternalBuffer(size=${t}) => id=${a}, buffer is the same, skip.`),a;if(this.backend.capturedCommandList.has(this.backend.currentSessionId))throw new Error(`Registering a different external buffer under graph capture mode is not supported yet.
             Please use the previous external buffer!`)}else a=Fi();return this.storageCache.set(a,{gpuData:{id:a,type:0,buffer:e},originalSize:t}),De("verbose",()=>`[WebGPU] GpuDataManager.registerExternalBuffer(size=${t}) => id=${a}, registered.`),a}unregisterExternalBuffer(e){e!==void 0&&(this.storageCache.delete(e),De("verbose",()=>`[WebGPU] GpuDataManager.unregisterExternalBuffer() => id=${e}`))}create(e,t=GPUBufferUsage.STORAGE|GPUBufferUsage.COPY_SRC|GPUBufferUsage.COPY_DST){let r=vl(e),a,n=(t&GPUBufferUsage.STORAGE)===GPUBufferUsage.STORAGE,i=(t&GPUBufferUsage.UNIFORM)===GPUBufferUsage.UNIFORM;if(n||i){let u=(n?this.freeBuffers:this.freeUniformBuffers).get(r);u?u.length>0?a=u.pop():a=this.backend.device.createBuffer({size:r,usage:t}):a=this.backend.device.createBuffer({size:r,usage:t})}else a=this.backend.device.createBuffer({size:r,usage:t});let s={id:Fi(),type:0,buffer:a};return this.storageCache.set(s.id,{gpuData:s,originalSize:Number(e)}),De("verbose",()=>`[WebGPU] GpuDataManager.create(size=${e}) => id=${s.id}`),s}get(e){return this.storageCache.get(e)?.gpuData}release(e){let t=typeof e=="bigint"?Number(e):e,r=this.storageCache.get(t);if(!r){if(this.storageCache.size===0)return 0;throw new Error("releasing data does not exist")}return De("verbose",()=>`[WebGPU] GpuDataManager.release(id=${t}), gpuDataId=${r.gpuData.id}`),this.storageCache.delete(t),this.buffersPending.push(r.gpuData.buffer),r.originalSize}async download(e,t){let r=this.storageCache.get(Number(e));if(!r)throw new Error("data does not exist");await Es(this.backend,r.gpuData.buffer,r.originalSize,t)}refreshPendingBuffers(){if(this.buffersPending.length!==0)if(this.backend.sessionStatus==="default"){for(let e of this.buffersPending){let t=Li.get(e.size);if((e.usage&GPUBufferUsage.STORAGE)===GPUBufferUsage.STORAGE){let r=this.freeBuffers.get(e.size)||[];t===void 0||r.length>=t?e.destroy():r.push(e)}else if((e.usage&GPUBufferUsage.UNIFORM)===GPUBufferUsage.UNIFORM){let r=this.freeUniformBuffers.get(e.size)||[];t===void 0||r.length>=t?e.destroy():r.push(e)}else e.destroy()}this.buffersPending=[]}else{let e=this.capturedPendingBuffers.get(this.backend.currentSessionId);e||(e=[],this.capturedPendingBuffers.set(this.backend.currentSessionId,e));for(let t of this.buffersPending)e.push(t);this.buffersPending=[]}}dispose(){this.freeBuffers.forEach(e=>{e.forEach(t=>{t.destroy()})}),this.freeUniformBuffers.forEach(e=>{e.forEach(t=>{t.destroy()})}),this.storageCache.forEach(e=>{e.gpuData.buffer.destroy()}),this.capturedPendingBuffers.forEach(e=>{e.forEach(t=>{t.destroy()})}),this.storageCache=new Map,this.freeBuffers=new Map,this.freeUniformBuffers=new Map,this.capturedPendingBuffers=new Map}onCreateSession(){this.sessionCount+=1}onReleaseSession(e){let t=this.capturedPendingBuffers.get(e);t&&(t.forEach(r=>{r.destroy()}),this.capturedPendingBuffers.delete(e)),this.sessionCount-=1,this.sessionCount===0&&(De("warning",()=>"[WebGPU] Clearing webgpu buffer cache"),this.storageCache.forEach(r=>{r.gpuData.buffer.destroy()}),this.storageCache=new Map)}},gf=(...e)=>new $l(...e)}),tt=Z(()=>{"use strict";xl=class{constructor(e){Object.assign(this,e)}get cacheKey(){return this.key||(this.key=Object.getOwnPropertyNames(this).sort().map(e=>`${this[e]}`).join(";")),this.key}},Le=e=>new xl(e)}),be=Z(()=>{"use strict";ge(),ve(),ta=64,bn=(e,t)=>{if(t===3)throw new Error("vec3 has same alignment as vec4, use vec4 instead");switch(Number(e)){case 10:return t>1?`vec${t}<f16>`:"f16";case 1:return t>1?`vec${t}<f32>`:"f32";case 6:return t>1?`vec${t}<i32>`:"i32";case 12:return t>1?`vec${t}<u32>`:"u32";case 7:if(t>1)throw new Error("currently not supported vecX of uint64 yet");return["vec2<u32>","i32"];case 13:if(t>1)throw new Error("currently not supported vecX of uint64 yet");return["vec2<u32>","u32"];case 9:if(t!==4)throw new Error("bool must be vec4");return["u32","vec4<bool>"];case 22:return"i32";case 21:return"u32";default:throw new Error(`Unknown data type: ${e}`)}},st=(e,t=1)=>{let r=bn(e,t);return typeof r=="string"?r:r[0]},it=(e,t=1)=>{let r=bn(e,t);return typeof r=="string"?r:r[1]},ce=(...e)=>{let t=[];return e.forEach(r=>{r.length!==0&&t.push({type:12,data:r},{type:12,data:q.computeStrides(r)})}),t},et=e=>e%4===0?4:e%2===0?2:1,Ts=(e="f32",t,r="0")=>!t||t===1?`${e}(${r})`:`vec${t}<${e}>(${r})`,Jr=(e,t,r)=>e==="f32"?r:t===1?`f32(${r})`:`vec${t}<f32>(${r})`,hr=(e,t)=>t===4?`(${e}.x + ${e}.y + ${e}.z + ${e}.w)`:t===2?`(${e}.x + ${e}.y)`:t===3?`(${e}.x + ${e}.y + ${e}.z)`:e,de=(e,t,r,a)=>e.startsWith("uniforms.")&&r>4?typeof t=="string"?a==="f16"?`${e}[(${t}) / 8][(${t}) % 8 / 4][(${t}) % 8 % 4]`:`${e}[(${t}) / 4][(${t}) % 4]`:a==="f16"?`${e}[${Math.floor(t/8)}][${Math.floor(t%8/4)}][${t%8%4}]`:`${e}[${Math.floor(t/4)}][${t%4}]`:r>1?`${e}[${t}]`:e,ka=(e,t,r,a,n)=>{let i=typeof r=="number",s=i?r:r.length,u=[...new Array(s).keys()],d=s<2?"u32":s<=4?`vec${s}<u32>`:`array<u32, ${s}>`,c=bn(t,n),m=typeof c=="string"?c:c[1],g=typeof c=="string"?c:c[0],y={indices:d,value:m,storage:g,tensor:t},b=j=>typeof j=="string"?j:`${j}u`,v={offsetToIndices:!1,indicesToOffset:!1,broadcastedIndicesToOffset:!1,set:!1,setByIndices:!1,get:!1,getByIndices:!1},I=i?"uniforms.":"",z=`${I}${e}_shape`,S=`${I}${e}_strides`,k="";for(let j=0;j<s-1;j++)k+=`
    let dim${j} = current / ${de(S,j,s)};
    let rest${j} = current % ${de(S,j,s)};
    indices[${j}] = dim${j};
    current = rest${j};
    `;k+=`indices[${s-1}] = current;`;let R=s<2?"":`
  fn o2i_${e}(offset: u32) -> ${y.indices} {
    var indices: ${y.indices};
    var current = offset;
    ${k}
    return indices;
  }`,C=j=>(v.offsetToIndices=!0,s<2?j:`o2i_${e}(${j})`),D=[];if(s>=2)for(let j=s-1;j>=0;j--)D.push(`${de(S,j,s)} * (indices[${j}])`);let M=s<2?"":`
  fn i2o_${e}(indices: ${y.indices}) -> u32 {
    return ${D.join("+")};
  }`,N=j=>(v.indicesToOffset=!0,s<2?j:`i2o_${e}(${j})`),T=(...j)=>s===0?"0u":`${y.indices}(${j.map(b).join(",")})`,K=(j,ie)=>s<2?`${j}`:`${de(j,ie,s)}`,X=(j,ie,re)=>s<2?`${j}=${re};`:`${de(j,ie,s)}=${re};`,oe={},ne=(j,ie)=>{v.broadcastedIndicesToOffset=!0;let re=`${ie.name}broadcastedIndicesTo${e}Offset`;if(re in oe)return`${re}(${j})`;let se=[];for(let Ge=s-1;Ge>=0;Ge--){let ht=ie.indicesGet("outputIndices",Ge+ie.rank-s);se.push(`${K(S,Ge)} * (${ht} % ${K(z,Ge)})`)}return oe[re]=`fn ${re}(outputIndices: ${ie.type.indices}) -> u32 {
             return ${se.length>0?se.join("+"):"0u"};
           }`,`${re}(${j})`},H=(j,ie)=>(()=>{if(y.storage===y.value)return`${e}[${j}]=${ie};`;if(y.storage==="vec2<u32>"&&y.value==="i32")return`${e}[${j}]=vec2<u32>(u32(${ie}), select(0u, 0xFFFFFFFFu, ${ie} < 0));`;if(y.storage==="vec2<u32>"&&y.value==="u32")return`${e}[${j}]=vec2<u32>(u32(${ie}), 0u);`;if(y.storage==="u32"&&y.value==="vec4<bool>")return`${e}[${j}]=dot(vec4<u32>(0x1, 0x100, 0x10000, 0x1000000), vec4<u32>(${ie}));`;throw new Error(`not supported combination of storage type ${y.storage} and value type ${y.value} yet`)})(),ee=j=>(()=>{if(y.storage===y.value)return`${e}[${j}]`;if(y.storage==="vec2<u32>"&&y.value==="i32")return`i32(${e}[${j}].x)`;if(y.storage==="vec2<u32>"&&y.value==="u32")return`u32(${e}[${j}].x)`;if(y.storage==="u32"&&y.value==="vec4<bool>")return`vec4<bool>(bool(${e}[${j}] & 0xFFu), bool(${e}[${j}] & 0xFF00u), bool(${e}[${j}] & 0xFF0000u), bool(${e}[${j}] & 0xFF000000u))`;throw new Error(`not supported combination of storage type ${y.storage} and value type ${y.value} yet`)})(),L=s<2?"":`
  fn get_${e}ByIndices(indices: ${y.indices}) -> ${m} {
    return ${ee(`i2o_${e}(indices)`)};
  }`,Q=s<2?"":(()=>{let j=u.map(re=>`d${re}: u32`).join(", "),ie=u.map(re=>`d${re}`).join(", ");return`
  fn get_${e}(${j}) -> ${m} {
    return get_${e}ByIndices(${T(ie)});
  }`})(),Y=(...j)=>{if(j.length!==s)throw new Error(`indices length must be ${s}`);let ie=j.map(b).join(",");return s===0?ee("0u"):s===1?ee(ie[0]):(v.get=!0,v.getByIndices=!0,v.indicesToOffset=!0,`get_${e}(${ie})`)},Te=j=>s<2?ee(j):(v.getByIndices=!0,v.indicesToOffset=!0,`get_${e}ByIndices(${j})`),me=s<2?"":`
  fn set_${e}ByIndices(indices: ${y.indices}, value: ${m}) {
    ${H(`i2o_${e}(indices)`,"value")}
  }`,_e=s<2?"":(()=>{let j=u.map(re=>`d${re}: u32`).join(", "),ie=u.map(re=>`d${re}`).join(", ");return`
  fn set_${e}(${j}, value: ${m}) {
    set_${e}ByIndices(${T(ie)}, value);
  }`})();return{impl:()=>{let j=[],ie=!1;return v.offsetToIndices&&(j.push(R),ie=!0),v.indicesToOffset&&(j.push(M),ie=!0),v.broadcastedIndicesToOffset&&(Object.values(oe).forEach(re=>j.push(re)),ie=!0),v.set&&(j.push(_e),ie=!0),v.setByIndices&&(j.push(me),ie=!0),v.get&&(j.push(Q),ie=!0),v.getByIndices&&(j.push(L),ie=!0),!i&&ie&&j.unshift(`const ${z} = ${y.indices}(${r.join(",")});`,`const ${S} = ${y.indices}(${q.computeStrides(r).join(",")});`),j.join(`
`)},type:y,offsetToIndices:C,indicesToOffset:N,broadcastedIndicesToOffset:ne,indices:T,indicesGet:K,indicesSet:X,set:(...j)=>{if(j.length!==s+1)throw new Error(`indices length must be ${s}`);let ie=j[s];if(typeof ie!="string")throw new Error("value must be string");let re=j.slice(0,s).map(b).join(",");return s===0?H("0u",ie):s===1?H(re[0],ie):(v.set=!0,v.setByIndices=!0,v.indicesToOffset=!0,`set_${e}(${re}, ${ie})`)},setByOffset:H,setByIndices:(j,ie)=>s<2?H(j,ie):(v.setByIndices=!0,v.indicesToOffset=!0,`set_${e}ByIndices(${j}, ${ie});`),get:Y,getByOffset:ee,getByIndices:Te,usage:a,name:e,strides:S,shape:z,rank:s}},G=(e,t,r,a=1)=>ka(e,t,r,"input",a),ue=(e,t,r,a=1)=>ka(e,t,r,"output",a),_f=(e,t,r)=>ka(e,t,r,"atomicOutput",1),ro=(e,t,r,a=1)=>ka(e,t,r,"internal",a),kl=class{constructor(e,t){this.normalizedDispatchGroup=e,this.limits=t,this.internalVariables=[],this.variables=[],this.uniforms=[],this.variableIndex=0}guardAgainstOutOfBoundsWorkgroupSizes(e){return`if (global_idx >= ${typeof e=="number"?`${e}u`:e}) { return; }`}mainStart(e=ta){let t=typeof e=="number"?e:e[0],r=typeof e=="number"?1:e[1],a=typeof e=="number"?1:e[2];if(t>this.limits.maxComputeWorkgroupSizeX||r>this.limits.maxComputeWorkgroupSizeY||a>this.limits.maxComputeWorkgroupSizeZ)throw new Error(`workgroup size [${t}, ${r}, ${a}] exceeds the maximum workgroup size [${this.limits.maxComputeWorkgroupSizeX}, ${this.limits.maxComputeWorkgroupSizeY}, ${this.limits.maxComputeWorkgroupSizeZ}].`);if(t*r*a>this.limits.maxComputeInvocationsPerWorkgroup)throw new Error(`workgroup size [${t}, ${r}, ${a}] exceeds the maximum workgroup invocations ${this.limits.maxComputeInvocationsPerWorkgroup}.`);let n=this.normalizedDispatchGroup[1]===1&&this.normalizedDispatchGroup[2]===1,i=n?`@builtin(global_invocation_id) global_id : vec3<u32>,
    @builtin(workgroup_id) workgroup_id : vec3<u32>,
    @builtin(local_invocation_index) local_idx : u32,
    @builtin(local_invocation_id) local_id : vec3<u32>`:`@builtin(global_invocation_id) global_id : vec3<u32>,
                                             @builtin(local_invocation_id) local_id : vec3<u32>,
    @builtin(local_invocation_index) local_idx : u32,
    @builtin(workgroup_id) workgroup_id : vec3<u32>,
    @builtin(num_workgroups) num_workgroups : vec3<u32>`,s=n?`let global_idx = global_id.x;
         let workgroup_index = workgroup_id.x;`:`let workgroup_index = workgroup_id.z * num_workgroups[0] * num_workgroups[1] +
             workgroup_id.y * num_workgroups[0] + workgroup_id.x;
         let global_idx = workgroup_index * ${t*r*a}u + local_idx;`;return`@compute @workgroup_size(${t}, ${r}, ${a})
  fn main(${i}) {
    ${s}
  `}appendVariableUniforms(e){e.rank!==0&&(e.shape.startsWith("uniforms.")&&this.uniforms.push({name:e.shape.replace("uniforms.",""),type:"u32",length:e.rank}),e.strides.startsWith("uniforms.")&&this.uniforms.push({name:e.strides.replace("uniforms.",""),type:"u32",length:e.rank}))}declareVariable(e,t){if(e.usage==="internal")throw new Error("cannot use internal variable with declareVariable(). use registerInternalVariables() instead.");this.variables.push(e),this.appendVariableUniforms(e);let r=e.usage==="input"?"read":"read_write",a=e.usage==="atomicOutput"?"atomic<i32>":e.type.storage;return`@group(0) @binding(${t}) var<storage, ${r}> ${e.name}: array<${a}>;`}declareVariables(...e){return e.map(t=>this.declareVariable(t,this.variableIndex++)).join(`
`)}registerInternalVariable(e){if(e.usage!=="internal")throw new Error("cannot use input or output variable with registerInternalVariable(). use declareVariables() instead.");this.internalVariables.push(e),this.appendVariableUniforms(e)}registerInternalVariables(...e){return e.forEach(t=>this.registerInternalVariable(t)),this}registerUniform(e,t,r=1){return this.uniforms.push({name:e,type:t,length:r}),this}registerUniforms(e){return this.uniforms=this.uniforms.concat(e),this}uniformDeclaration(){if(this.uniforms.length===0)return"";let e=[];for(let{name:t,type:r,length:a}of this.uniforms)if(a&&a>4)r==="f16"?e.push(`@align(16) ${t}:array<mat2x4<${r}>, ${Math.ceil(a/8)}>`):e.push(`${t}:array<vec4<${r}>, ${Math.ceil(a/4)}>`);else{let n=a==null||a===1?r:`vec${a}<${r}>`;e.push(`${t}:${n}`)}return`
      struct Uniforms { ${e.join(", ")} };
      @group(0) @binding(${this.variableIndex}) var<uniform> uniforms: Uniforms;`}get additionalImplementations(){return this.uniformDeclaration()+this.variables.map(e=>e.impl()).join(`
`)+this.internalVariables.map(e=>e.impl()).join(`
`)}get variablesInfo(){if(this.uniforms.length===0)return;let e=t=>[12,10,1,6][["u32","f16","f32","i32"].indexOf(t)];return this.uniforms.map(t=>[e(t.type),t.length??1])}},yf=(e,t)=>new kl(e,t)}),gr=Z(()=>{"use strict";ge(),ve(),tt(),be(),Sl=(e,t)=>{if(!e||e.length!==1)throw new Error("Transpose requires 1 input.");if(t.length!==0&&t.length!==e[0].dims.length)throw new Error(`perm size ${t.length} does not match input rank ${e[0].dims.length}`)},qi=(e,t)=>t.length!==0?t:[...new Array(e).keys()].reverse(),El=(e,t)=>q.sortBasedOnPerm(e,qi(e.length,t)),Tl=(e,t,r,a)=>{let n=`fn perm(i: ${a.type.indices}) -> ${r.type.indices} {
    var a: ${r.type.indices};`;for(let i=0;i<t;++i)n+=`a[${e[i]}]=i[${i}];`;return n+="return a;}"},Il=(e,t)=>{let r=[],a=[];for(let n=0;n<e.length;++n)e[n]!==1&&r.push(e[n]),e[t[n]]!==1&&a.push(t[n]);return{newShape:r,newPerm:a}},zl=(e,t)=>{let r=0;for(let a=0;a<e.length;++a)if(t[e[a]]!==1){if(e[a]<r)return!1;r=e[a]}return!0},bt=(e,t)=>{let r=e.dataType,a=e.dims.length,n=qi(a,t),i=El(e.dims,n),s=e.dims,u=i,d=a<2||zl(n,e.dims),c;if(d)return c=v=>{let I=G("input",r,s,4),z=ue("output",r,u,4);return`
  ${v.registerUniform("output_size","u32").declareVariables(I,z)}
  ${v.mainStart()}
    ${v.guardAgainstOutOfBoundsWorkgroupSizes("uniforms.output_size")}
    output[global_idx] = input[global_idx];
  }`},{name:"TransposeCopy",shaderCache:{inputDependencies:["type"]},getRunData:()=>{let v=q.size(i);return{outputs:[{dims:i,dataType:e.dataType}],dispatchGroup:{x:Math.ceil(v/64/4)},programUniforms:[{type:12,data:Math.ceil(v/4)}]}},getShaderSource:c};let{newShape:m,newPerm:g}=Il(e.dims,n),y=q.areEqual(g,[2,3,1]),b=q.areEqual(g,[3,1,2]);if(m.length===2||y||b){s=y?[m[0],m[1]*m[2]]:b?[m[0]*m[1],m[2]]:m,u=[s[1],s[0]];let v=16;return c=I=>{let z=G("a",r,s.length),S=ue("output",r,u.length);return`
  ${I.registerUniform("output_size","u32").declareVariables(z,S)}
  var<workgroup> tile : array<array<${S.type.value}, ${v+1}>, ${v}>;
  ${I.mainStart([v,v,1])}
    let stride = (uniforms.output_shape[1] - 1) / ${v} + 1;
    let workgroup_id_x = workgroup_index % stride;
    let workgroup_id_y = workgroup_index / stride;
    let input_col = workgroup_id_y * ${v}u + local_id.x;
    let input_row = workgroup_id_x * ${v}u + local_id.y;
    if (input_row < uniforms.a_shape[0] && input_col < uniforms.a_shape[1]) {
      tile[local_id.y][local_id.x] = ${z.getByIndices(`${z.type.indices}(input_row, input_col)`)};
    }
    workgroupBarrier();

    let output_col = workgroup_id_x * ${v}u + local_id.x;
    let output_row = workgroup_id_y * ${v}u + local_id.y;
    if (output_row < uniforms.output_shape[0] && output_col < uniforms.output_shape[1]) {
      ${S.setByIndices(`${S.type.indices}(output_row, output_col)`,"tile[local_id.x][local_id.y]")}
    }
  }`},{name:"TransposeShared",shaderCache:{inputDependencies:["type"]},getRunData:()=>{let I=q.size(i);return{outputs:[{dims:i,dataType:e.dataType}],dispatchGroup:{x:Math.ceil(u[1]/v),y:Math.ceil(u[0]/v)},programUniforms:[{type:12,data:I},...ce(s,u)]}},getShaderSource:c}}return c=v=>{let I=G("a",r,s.length),z=ue("output",r,u.length);return`
  ${v.registerUniform("output_size","u32").declareVariables(I,z)}

  ${Tl(n,a,I,z)}

  ${v.mainStart()}
    ${v.guardAgainstOutOfBoundsWorkgroupSizes("uniforms.output_size")}

    let indices = ${z.offsetToIndices("global_idx")};
    let aIndices = perm(indices);

    ${z.setByOffset("global_idx",I.getByIndices("aIndices"))}
  }`},{name:"Transpose",shaderCache:{hint:`${t}`,inputDependencies:["rank"]},getRunData:()=>{let v=q.size(i);return{outputs:[{dims:i,dataType:e.dataType}],dispatchGroup:{x:Math.ceil(v/64)},programUniforms:[{type:12,data:v},...ce(s,u)]}},getShaderSource:c}},wf=(e,t)=>{Sl(e.inputs,t.perm),e.compute(bt(e.inputs[0],t.perm))},vf=e=>Le({perm:e.perm})}),E_=Z(()=>{"use strict";ge(),ve(),be(),ao(),gr(),Cl={max:"select(bestValue, candidate, candidate > bestValue)",min:"select(bestValue, candidate, candidate < bestValue)",mean:"bestValue + candidate",sum:"bestValue + candidate",prod:"bestValue * candidate",sumSquare:"bestValue + candidate * candidate",logSumExp:"bestValue + exp(candidate)",l1:"bestValue + abs(candidate)",l2:"bestValue + candidate * candidate",logSum:"bestValue + candidate"},Al={max:"select(bestValue, candidate, candidate > bestValue)",min:"select(bestValue, candidate, candidate < bestValue)",mean:"bestValue + candidate",sum:"bestValue + candidate",prod:"bestValue * candidate",sumSquare:"bestValue + candidate",logSumExp:"bestValue + candidate",l1:"bestValue + candidate",l2:"bestValue + candidate",logSum:"bestValue + candidate"},Rl={max:"_A[offset]",min:"_A[offset]",mean:"0",sum:"0",prod:"1",sumSquare:"0",logSumExp:"0",l1:"0",l2:"0",logSum:"0"},Ol={max:"bestValue",min:"bestValue",sum:"bestValue",prod:"bestValue",sumSquare:"bestValue",logSumExp:"log(bestValue)",l1:"bestValue",l2:"sqrt(bestValue)",logSum:"log(bestValue)"},Dl=(e,t)=>{let r=[];for(let a=t-e;a<t;++a)r.push(a);return r},Bl=(e,t)=>{let r=[],a=e.length;for(let i=0;i<a;i++)t.indexOf(i)===-1&&r.push(e[i]);let n=t.map(i=>e[i]);return[r,n]},Ml=(e,t)=>{let r=e.length+t.length,a=[],n=0;for(let i=0;i<r;i++)t.indexOf(i)===-1?a.push(e[n++]):a.push(1);return a},Nl=(e,t)=>{for(let r=0;r<e.length;++r)if(e[e.length-r-1]!==t-1-r)return!1;return!0},Pl=(e,t)=>{let r=[];if(!Nl(e,t)){for(let a=0;a<t;++a)e.indexOf(a)===-1&&r.push(a);e.forEach(a=>r.push(a))}return r},Ul=(e,t,r,a,n,i,s)=>{let u=r[0].dims,d=q.size(i),c=q.size(s),m=G("_A",r[0].dataType,u),g=ue("output",n,i),y=64;d===1&&(y=256);let b=`
          var<workgroup> aBestValues : array<f32, ${y}>;
       `,v=I=>`
        ${I.registerUniform("reduceSize","u32").declareVariables(m,g)}
        ${b}
        fn DIV_CEIL(a : u32, b : u32) -> u32 {
          return ((a - 1u) / b + 1u);
         }
         ${I.mainStart(y)}

          let outputIndex = global_idx / ${y};
          let offset = outputIndex * uniforms.reduceSize;

          var bestValue = f32(${Rl[a]});
          let Length = uniforms.reduceSize;
          for (var k = local_idx; k < Length; k = k + ${y}) {
           let candidate = f32(${m.getByOffset("offset + k")});
           bestValue = ${Cl[a]};
          }
          aBestValues[local_idx] = bestValue;
          workgroupBarrier();

         var reduceSize = min(Length, ${y}u);
         for (var currentSize = reduceSize / 2u; reduceSize > 1u;
             currentSize = reduceSize / 2u) {
           let interval = DIV_CEIL(reduceSize, 2u);
           if (local_idx < currentSize) {
            let candidate = aBestValues[local_idx + interval];
            bestValue = ${Al[a]};
            aBestValues[local_idx] = bestValue;
           }
           reduceSize = interval;
           workgroupBarrier();
         }

         if (local_idx == 0u) {
          ${g.setByOffset("outputIndex",`${a==="mean"?`${g.type.storage}(bestValue / f32(uniforms.reduceSize))`:`${g.type.storage}(${Ol[a]})`}`)};
         }
        }`;return{name:e,shaderCache:{hint:`${t};${y}`,inputDependencies:["type"]},getShaderSource:v,getRunData:()=>({outputs:[{dims:i,dataType:n}],dispatchGroup:{x:d},programUniforms:[{type:12,data:c}]})}},Dt=(e,t,r,a)=>{let n=e.inputs.length===1?r:Is(e.inputs,r),i=n.axes;i.length===0&&!n.noopWithEmptyAxes&&(i=e.inputs[0].dims.map((b,v)=>v));let s=q.normalizeAxes(i,e.inputs[0].dims.length),u=s,d=e.inputs[0],c=Pl(u,e.inputs[0].dims.length);c.length>0&&(d=e.compute(bt(e.inputs[0],c),{inputs:[0],outputs:[-1]})[0],u=Dl(u.length,d.dims.length));let[m,g]=Bl(d.dims,u),y=m;n.keepDims&&(y=Ml(m,s)),e.compute(Ul(t,n.cacheKey,[d],a,e.inputs[0].dataType,y,g),{inputs:[d]})},bf=(e,t)=>{Dt(e,"ReduceMeanShared",t,"mean")},$f=(e,t)=>{Dt(e,"ReduceL1Shared",t,"l1")},xf=(e,t)=>{Dt(e,"ReduceL2Shared",t,"l2")},kf=(e,t)=>{Dt(e,"ReduceLogSumExpShared",t,"logSumExp")},Sf=(e,t)=>{Dt(e,"ReduceMaxShared",t,"max")},Ef=(e,t)=>{Dt(e,"ReduceMinShared",t,"min")},Tf=(e,t)=>{Dt(e,"ReduceProdShared",t,"prod")},If=(e,t)=>{Dt(e,"ReduceSumShared",t,"sum")},zf=(e,t)=>{Dt(e,"ReduceSumSquareShared",t,"sumSquare")},Cf=(e,t)=>{Dt(e,"ReduceLogSumShared",t,"logSum")}}),ao=Z(()=>{"use strict";ge(),ve(),tt(),be(),E_(),Bt=e=>{if(!e||e.length===0||e.length>2)throw new Error("Reduce op requires 1 or 2 inputs.");if(e.length===2&&e[1].dims.length!==1)throw new Error("Invalid axes input dims.")},Ll=e=>["","",`var value = ${e.getByIndices("input_indices")};`,""],Bn=(e,t,r,a,n,i,s=!1,u=!1)=>{let d=[],c=r[0].dims,m=c.length,g=q.normalizeAxes(n,m),y=!u&&g.length===0;c.forEach((I,z)=>{y||g.indexOf(z)>=0?s&&d.push(1):d.push(I)});let b=d.length,v=q.size(d);return{name:e,shaderCache:t,getShaderSource:I=>{let z=[],S=G("_A",r[0].dataType,m),k=ue("output",i,b),R=a(S,k,g),C=R[2];for(let D=0,M=0;D<m;D++)y||g.indexOf(D)>=0?(s&&M++,C=`for(var j${D}: u32 = 0; j${D} < ${c[D]}; j${D}++) {
                  ${R[2].includes("last_index")?`let last_index = j${D};`:""}
                  ${S.indicesSet("input_indices",D,`j${D}`)}
                  ${C}
                }`):(z.push(`${S.indicesSet("input_indices",D,k.indicesGet("output_indices",M))};`),M++);return`

        ${I.registerUniform("output_size","u32").declareVariables(S,k)}

        ${I.mainStart()}
          ${I.guardAgainstOutOfBoundsWorkgroupSizes("uniforms.output_size")}
          var input_indices: ${S.type.indices};
          let output_indices = ${k.offsetToIndices("global_idx")};

          ${z.join(`
`)}
          ${R[0]}       // init ops for reduce max/min
          ${R[1]}
          ${C}
          ${R[3]}
          ${R.length===4?k.setByOffset("global_idx","value"):R.slice(4).join(`
`)}
        }`},getRunData:()=>({outputs:[{dims:d,dataType:i}],dispatchGroup:{x:Math.ceil(v/64)},programUniforms:[{type:12,data:v},...ce(c,d)]})}},Is=(e,t)=>{let r=[];return e[1].dims[0]>0&&e[1].getBigInt64Array().forEach(a=>r.push(Number(a))),Le({axes:r,keepDims:t.keepDims,noopWithEmptyAxes:t.noopWithEmptyAxes})},Mt=(e,t,r,a)=>{let n=e.inputs,i=n.length===1?r:Is(n,r);e.compute(Bn(t,{hint:i.cacheKey,inputDependencies:["rank"]},[n[0]],i.noopWithEmptyAxes&&i.axes.length===0?Ll:a,i.axes,n[0].dataType,i.keepDims,i.noopWithEmptyAxes),{inputs:[0]})},Fl=(e,t)=>{Bt(e.inputs),Mt(e,"ReduceLogSum",t,(r,a)=>[`var value = ${a.type.storage}(0);`,"",`value += ${r.getByIndices("input_indices")};`,"value = log(value);"])},ql=(e,t)=>{Bt(e.inputs),Mt(e,"ReduceL1",t,(r,a)=>[`var value = ${a.type.storage}(0);`,"",`value += abs(${r.getByIndices("input_indices")});`,""])},Wl=(e,t)=>{Bt(e.inputs),Mt(e,"ReduceL2",t,(r,a)=>[`var t = ${a.type.value}(0); var value = ${a.type.value}(0);`,"",`t = ${r.getByIndices("input_indices")}; value += (t * t);`,"value = sqrt(value);"])},Gl=(e,t)=>{Bt(e.inputs),Mt(e,"ReduceLogSumExp",t,(r,a)=>[`var value = ${a.type.storage}(0);`,"",`value += exp(${r.getByIndices("input_indices")});`,"value = log(value);"])},Vl=(e,t)=>{Bt(e.inputs),Mt(e,"ReduceMax",t,(r,a,n)=>{let i=[];for(let s=0;s<r.rank;s++)(n.indexOf(s)>=0||n.length===0)&&i.push(r.indicesSet("input_indices",s,0));return[`${i.join(`
`)}`,`var value = ${r.getByIndices("input_indices")};`,`value = max(value, ${r.getByIndices("input_indices")});`,""]})},Hl=(e,t)=>{Bt(e.inputs),Mt(e,"ReduceMean",t,(r,a,n)=>{let i=1;for(let s=0;s<r.rank;s++)(n.indexOf(s)>=0||n.length===0)&&(i*=e.inputs[0].dims[s]);return["var sum = f32(0);","",`sum += f32(${r.getByIndices("input_indices")});`,`let value = ${a.type.value}(sum / ${i});`]})},jl=(e,t)=>{Bt(e.inputs),Mt(e,"ReduceMin",t,(r,a,n)=>{let i=[];for(let s=0;s<r.rank;s++)(n.indexOf(s)>=0||n.length===0)&&i.push(`input_indices[${s}] = 0;`);return[`${i.join(`
`)}`,`var value = ${r.getByIndices("input_indices")};`,`value = min(value, ${r.getByIndices("input_indices")});`,""]})},Kl=(e,t)=>{Bt(e.inputs),Mt(e,"ReduceProd",t,(r,a)=>[`var value = ${a.type.storage}(1);`,"",`value *= ${r.getByIndices("input_indices")};`,""])},Zl=(e,t)=>{Bt(e.inputs),Mt(e,"ReduceSum",t,(r,a)=>[`var value = ${a.type.storage}(0);`,"",`value += ${r.getByIndices("input_indices")};`,""])},Yl=(e,t)=>{Bt(e.inputs),Mt(e,"ReduceSumSquare",t,(r,a)=>[`var t = ${a.type.value}(0); var value = ${a.type.value}(0);`,"",`t = ${r.getByIndices("input_indices")}; value += t * t;`,""])},Nt=(e,t,r)=>{if(t.length===0)return r;let a=1,n=1;for(let i=0;i<t.length;i++)t.indexOf(i)===-1?a*=e[i]:n*=e[i];return n<32&&a>1024},Af=(e,t)=>{Nt(e.inputs[0].dims,t.axes,t.noopWithEmptyAxes)?Hl(e,t):bf(e,t)},Rf=(e,t)=>{Nt(e.inputs[0].dims,t.axes,t.noopWithEmptyAxes)?ql(e,t):$f(e,t)},Of=(e,t)=>{Nt(e.inputs[0].dims,t.axes,t.noopWithEmptyAxes)?Wl(e,t):xf(e,t)},Df=(e,t)=>{Nt(e.inputs[0].dims,t.axes,t.noopWithEmptyAxes)?Gl(e,t):kf(e,t)},Bf=(e,t)=>{Nt(e.inputs[0].dims,t.axes,t.noopWithEmptyAxes)?Vl(e,t):Sf(e,t)},Mf=(e,t)=>{Nt(e.inputs[0].dims,t.axes,t.noopWithEmptyAxes)?jl(e,t):Ef(e,t)},Nf=(e,t)=>{Nt(e.inputs[0].dims,t.axes,t.noopWithEmptyAxes)?Kl(e,t):Tf(e,t)},Pf=(e,t)=>{Nt(e.inputs[0].dims,t.axes,t.noopWithEmptyAxes)?Zl(e,t):If(e,t)},Uf=(e,t)=>{Nt(e.inputs[0].dims,t.axes,t.noopWithEmptyAxes)?Yl(e,t):zf(e,t)},Lf=(e,t)=>{Nt(e.inputs[0].dims,t.axes,t.noopWithEmptyAxes)?Fl(e,t):Cf(e,t)}}),T_=Z(()=>{"use strict";ge(),tt(),ao(),Wi=e=>{if(!e||e.length===0||e.length>2)throw new Error("ArgMinMaxOp op requires 1 or 2 inputs.");if(e[0].dataType!==1)throw new Error("Invalid input type.")},Ff=(e,t)=>{Wi(e.inputs);let r=(a,n,i)=>{let s=[];for(let u=0;u<a.rank;u++)(i.indexOf(u)>=0||i.length===0)&&s.push(`input_indices[${u}] = 0;`);return[`${s.join(`
`)}`,`var value = ${a.getByIndices("input_indices")};
var best_index : i32 = 0;`,`if (${a.getByIndices("input_indices")} ${t.selectLastIndex>0?"<=":"<"} value) {
         value = ${a.getByIndices("input_indices")};
         best_index = i32(last_index);
       }`,"",n.setByOffset("global_idx","best_index")]};e.compute(Bn("ArgMin",{hint:t.cacheKey,inputDependencies:["rank"]},[e.inputs[0]],r,[t.axis],7,t.keepDims),{inputs:[0]})},qf=(e,t)=>{Wi(e.inputs);let r=(a,n,i)=>{let s=[];for(let u=0;u<a.rank;u++)(i.indexOf(u)>=0||i.length===0)&&s.push(`input_indices[${u}] = 0;`);return[`${s.join(`
`)}`,`var value = ${a.getByIndices("input_indices")};
var best_index : i32 = 0;`,`if (${a.getByIndices("input_indices")} ${t.selectLastIndex>0?">=":">"} value) {
         value = ${a.getByIndices("input_indices")};
         best_index = i32(last_index);
       }`,"",n.setByOffset("global_idx","best_index")]};e.compute(Bn("argMax",{hint:t.cacheKey,inputDependencies:["rank"]},[e.inputs[0]],r,[t.axis],7,t.keepDims),{inputs:[0]})},zs=e=>Le(e)}),no=Z(()=>{"use strict";ge(),ve(),to(),be(),Xl=(e,t)=>{let r=e[0],a=e[1],n=e[2],i=e[3],s=e[4],u=e[5];if(s&&u)throw new Error("Attention cannot have both past and attention_bias");if(r.dims.length!==3)throw new Error('Input "input" must have 3 dimensions');let d=r.dims[0],c=r.dims[1],m=r.dims[2];if(n.dims.length!==1)throw new Error('Input "bias" is expected to have 1 dimensions');if(a.dims.length!==2)throw new Error('Input "weights" is expected to have 2 dimensions');if(a.dims[0]!==m)throw new Error("Input 1 dimension 0 should have same length as dimension 2 of input 0");if(n.dims[0]!==a.dims[1])throw new Error('Input "bias" dimension 0 should have same length as dimension 1 of input "weights"');let g=n.dims[0]/3,y=g,b=y;if(t.qkvHiddenSizes.length>0){if(t.qkvHiddenSizes.length!==3)throw new Error("qkv_hidden_sizes attribute should have 3 elements");for(let R of t.qkvHiddenSizes)if(R%t.numHeads!==0)throw new Error("qkv_hidden_sizes should be divisible by num_heads");g=t.qkvHiddenSizes[0],y=t.qkvHiddenSizes[1],b=t.qkvHiddenSizes[2]}let v=c;if(g!==y)throw new Error("qkv_hidden_sizes first element should be same as the second");if(n.dims[0]!==g+y+b)throw new Error('Input "bias" dimension 0 should have same length as sum of Q/K/V hidden sizes');let I=0;if(s){if(y!==b)throw new Error('Input "past" expect k_hidden_size == v_hidden_size');if(s.dims.length!==5)throw new Error('Input "past" must have 5 dimensions');if(s.dims[0]!==2)throw new Error('Input "past" first dimension must be 2');if(s.dims[1]!==d)throw new Error('Input "past" second dimension must be batch_size');if(s.dims[2]!==t.numHeads)throw new Error('Input "past" third dimension must be num_heads');if(s.dims[4]!==y/t.numHeads)throw new Error('Input "past" fifth dimension must be k_hidden_size / num_heads');t.pastPresentShareBuffer||(I=s.dims[3])}let z=v+I,S=-1,k=0;if(i)throw new Error("Mask not supported");if(s)throw new Error("past is not supported");if(u){if(u.dims.length!==4)throw new Error('Input "attention_bias" must have 4 dimensions');if(u.dims[0]!==d||u.dims[1]!==t.numHeads||u.dims[2]!==c||u.dims[3]!==z)throw new Error('Expect "attention_bias" shape (batch_size, num_heads, sequence_length, total_sequence_length)')}return{batchSize:d,sequenceLength:c,pastSequenceLength:I,kvSequenceLength:v,totalSequenceLength:z,maxSequenceLength:S,inputHiddenSize:m,hiddenSize:g,vHiddenSize:b,headSize:Math.floor(g/t.numHeads),vHeadSize:Math.floor(b/t.numHeads),numHeads:t.numHeads,isUnidirectional:!1,pastPresentShareBuffer:!1,maskFilterValue:t.maskFilterValue,maskType:k,scale:t.scale,broadcastResPosBias:!1,passPastInKv:!1,qkvFormat:1}},$n=(e,t,r)=>t&&e?`
      let total_sequence_length_input = u32(${t.getByOffset("0")});
      let present_sequence_length = max(total_sequence_length_input, uniforms.past_sequence_length);
      let is_subsequent_prompt: bool = sequence_length > 1 && sequence_length != total_sequence_length_input;
      let is_first_prompt: bool = is_subsequent_prompt == false && sequence_length == total_sequence_length_input;
      total_sequence_length = u32(${e?.getByOffset("batchIdx")}) + 1;
      var past_sequence_length: u32 = 0;
      if (is_first_prompt == false) {
        past_sequence_length = total_sequence_length - sequence_length;
      }
       `:`
    ${r?"let past_sequence_length = uniforms.past_sequence_length":""};
    let present_sequence_length = total_sequence_length;
    `,Ql=(e,t,r,a,n,i,s,u)=>{let d=et(s?1:i),c=64,m=i/d;m<c&&(c=32);let g=Math.ceil(i/d/c),y=[{type:12,data:t},{type:12,data:r},{type:12,data:a},{type:12,data:n},{type:12,data:m},{type:12,data:g}],b=st(e.dataType,d),v=it(1,d),I=["type"];s&&I.push("type"),u&&I.push("type");let z=S=>{let k=ue("x",e.dataType,e.dims,d),R=[k],C=s?G("seq_lens",s.dataType,s.dims):void 0;C&&R.push(C);let D=u?G("total_sequence_length_input",u.dataType,u.dims):void 0;D&&R.push(D);let M=it(e.dataType),N=[{name:"batch_size",type:"u32"},{name:"num_heads",type:"u32"},{name:"past_sequence_length",type:"u32"},{name:"sequence_length",type:"u32"},{name:"total_sequence_length",type:"u32"},{name:"elements_per_thread",type:"u32"}];return`
  var<workgroup> thread_max: array<f32, ${c}>;
  var<workgroup> thread_sum: array<f32, ${c}>;
  ${S.registerUniforms(N).declareVariables(...R)}
  ${S.mainStart([c,1,1])}
    let batchIdx = workgroup_id.z / uniforms.num_heads;
    let headIdx = workgroup_id.z % uniforms.num_heads;
    let sequence_length = uniforms.sequence_length;
    var total_sequence_length = uniforms.total_sequence_length;
    ${$n(C,D,!1)}
    let local_offset = local_idx * uniforms.elements_per_thread;
    let offset = (global_idx / ${c}) * uniforms.total_sequence_length + local_offset;
    let seq_causal_length = ${s?"u32(past_sequence_length + workgroup_id.y + 1)":"total_sequence_length"};
    var thread_max_vector = ${v}(-3.4028234663852886e+38f);
    for (var i: u32 = 0; i < uniforms.elements_per_thread && i + local_offset < seq_causal_length; i++) {
      thread_max_vector = max(${v}(x[offset + i]), thread_max_vector);
    }
    thread_max[local_idx] = ${(()=>{switch(d){case 1:return"thread_max_vector";case 2:return"max(thread_max_vector.x, thread_max_vector.y)";case 4:return"max(max(thread_max_vector.x, thread_max_vector.y), max(thread_max_vector.z, thread_max_vector.w))";default:throw new Error(`Unsupported components: ${d}`)}})()};
    workgroupBarrier();

    var max_value =  f32(-3.4028234663852886e+38f);
    for (var i = 0u; i < ${c}; i++) {
      max_value = max(thread_max[i], max_value);
    }

    var sum_vector = ${v}(0);
    for (var i: u32 = 0; i < uniforms.elements_per_thread && i + local_offset < seq_causal_length; i++) {
      sum_vector += exp(${v}(x[offset + i]) - max_value);
    }
    thread_sum[local_idx] = ${(()=>{switch(d){case 1:return"sum_vector";case 2:return"sum_vector.x + sum_vector.y";case 4:return"sum_vector.x + sum_vector.y + sum_vector.z + sum_vector.w";default:throw new Error(`Unsupported components: ${d}`)}})()};
    workgroupBarrier();

    var sum: f32 = 0;
    for (var i = 0u; i < ${c}; i++) {
      sum += thread_sum[i];
    }

    if (sum == 0) {
      for (var i: u32 = 0; i < uniforms.elements_per_thread && i + local_offset < seq_causal_length; i++) {
        x[offset + i] = ${k.type.value}(${M}(1.0) / ${M}(seq_causal_length));
      }
    } else {
      for (var i: u32 = 0; i < uniforms.elements_per_thread && i + local_offset < seq_causal_length; i++) {
        var f32input = ${v}(x[offset + i]);
        x[offset + i] = ${k.type.value}(exp(f32input - max_value) / sum);
      }
    }
      ${s?`
        for (var total_seq_id: u32 = seq_causal_length; total_seq_id + local_offset < uniforms.total_sequence_length; total_seq_id++) {
          x[offset + total_seq_id] = ${k.type.value}(${M}(0));
        }`:""};
  }`};return{name:"AttentionProbsSoftmax",shaderCache:{hint:`${c};${b};${d}`,inputDependencies:I},getShaderSource:z,getRunData:()=>({outputs:[],dispatchGroup:{x:1,y:n,z:t*r},programUniforms:y})}},Jl=(e,t,r,a,n,i,s,u,d)=>{let c=s+i.kvSequenceLength,m=[i.batchSize,i.numHeads,i.sequenceLength,c],g=e>1&&a,y=i.kvNumHeads?i.kvNumHeads:i.numHeads,b=g?[i.batchSize,y,c,i.headSize]:void 0,v=i.nReps?i.nReps:1,I=i.scale===0?1/Math.sqrt(i.headSize):i.scale,z=et(i.headSize),S=i.headSize/z,k=12,R={x:Math.ceil(c/k),y:Math.ceil(i.sequenceLength/k),z:i.batchSize*i.numHeads},C=[{type:12,data:i.sequenceLength},{type:12,data:S},{type:12,data:c},{type:12,data:i.numHeads},{type:12,data:i.headSize},{type:1,data:I},{type:12,data:s},{type:12,data:i.kvSequenceLength},{type:12,data:v}],D=g&&a&&q.size(a.dims)>0,M=["type","type"];D&&M.push("type"),n&&M.push("type"),u&&M.push("type"),d&&M.push("type");let N=[{dims:m,dataType:t.dataType,gpuDataType:0}];g&&N.push({dims:b,dataType:t.dataType,gpuDataType:0});let T=K=>{let X=G("q",t.dataType,t.dims,z),oe=G("key",r.dataType,r.dims,z),ne=[X,oe];if(D){let me=G("past_key",a.dataType,a.dims,z);ne.push(me)}n&&ne.push(G("attention_bias",n.dataType,n.dims));let H=u?G("seq_lens",u.dataType,u.dims):void 0;H&&ne.push(H);let ee=d?G("total_sequence_length_input",d.dataType,d.dims):void 0;ee&&ne.push(ee);let L=ue("output",t.dataType,m),Q=[L];g&&Q.push(ue("present_key",t.dataType,b,z));let Y=it(1,z),Te=[{name:"M",type:"u32"},{name:"K",type:"u32"},{name:"N",type:"u32"},{name:"num_heads",type:"u32"},{name:"head_size",type:"u32"},{name:"alpha",type:"f32"},{name:"past_sequence_length",type:"u32"},{name:"kv_sequence_length",type:"u32"},{name:"n_reps",type:"u32"}];return`
  const TILE_SIZE = ${k}u;

  var<workgroup> tileQ: array<${X.type.storage}, ${k*k}>;
  var<workgroup> tileK: array<${X.type.storage}, ${k*k}>;
  ${K.registerUniforms(Te).declareVariables(...ne,...Q)}
  ${K.mainStart([k,k,1])}
    // x holds the N and y holds the M
    let headIdx = workgroup_id.z % uniforms.num_heads;
    let kvHeadIdx = ${v===1?"headIdx":"headIdx / uniforms.n_reps"};
    let kv_num_heads = ${v===1?"uniforms.num_heads":"uniforms.num_heads / uniforms.n_reps"};
    let batchIdx = workgroup_id.z / uniforms.num_heads;
    let m = workgroup_id.y * TILE_SIZE;
    let n = workgroup_id.x * TILE_SIZE;
    let sequence_length = uniforms.M;
    var total_sequence_length = uniforms.N;
    ${$n(H,ee,!0)}
    let absKvHeadIdx = batchIdx * kv_num_heads + kvHeadIdx;
    let qOffset = workgroup_id.z * uniforms.M * uniforms.K + m * uniforms.K;
    ${D&&g?"let pastKeyOffset = absKvHeadIdx * uniforms.past_sequence_length * uniforms.K;":""};
    let kOffset = absKvHeadIdx * uniforms.kv_sequence_length * uniforms.K;
    ${g?"let presentKeyOffset = absKvHeadIdx * uniforms.N * uniforms.K;":""}
    var value = ${Y}(0);
    for (var w: u32 = 0u; w < uniforms.K; w += TILE_SIZE) {
      if (global_id.y < uniforms.M && w + local_id.x < uniforms.K) {
        tileQ[TILE_SIZE * local_id.y + local_id.x] = q[qOffset + local_id.y * uniforms.K + w + local_id.x];
      }
      if (n + local_id.y < uniforms.N && w + local_id.x < uniforms.K) {
        var idx = TILE_SIZE * local_id.y + local_id.x;
      ${D&&g?`
              if (n + local_id.y < past_sequence_length) {
                tileK[idx] = past_key[pastKeyOffset + (n + local_id.y) * uniforms.K + w + local_id.x];
              } else if (n + local_id.y - past_sequence_length < uniforms.kv_sequence_length) {
                tileK[idx] = key[kOffset + (n + local_id.y - past_sequence_length) * uniforms.K + w + local_id.x];
              }`:`
          if (n + local_id.y < uniforms.kv_sequence_length) {
            tileK[idx] = key[kOffset + (n + local_id.y) * uniforms.K + w + local_id.x];
          }`}
      ${g?`if (n + local_id.y < present_sequence_length) {
        present_key[presentKeyOffset + (n + local_id.y) * uniforms.K + w + local_id.x] = tileK[idx];
      }`:""}
      }
      workgroupBarrier();

      for (var k: u32 = 0u; k < TILE_SIZE && w+k < uniforms.K; k++) {
          value += ${Y}(tileQ[TILE_SIZE * local_id.y + k] * tileK[TILE_SIZE * local_id.x + k]);
      }

      workgroupBarrier();
    }

    if (global_id.y < uniforms.M && global_id.x < total_sequence_length) {
      let headOffset = workgroup_id.z * uniforms.M * uniforms.N;
      let outputIdx = headOffset + global_id.y * uniforms.N + global_id.x;
      var sum: f32 = ${(()=>{switch(z){case 1:return"value";case 2:return"value.x + value.y";case 4:return"value.x + value.y + value.z + value.w";default:throw new Error(`Unsupported components: ${z}`)}})()};
        output[outputIdx] = ${L.type.value} (sum * uniforms.alpha) + ${n?"attention_bias[outputIdx]":"0.0"};
    }
  }`};return{name:"AttentionProbs",shaderCache:{hint:`${z};${n!==void 0};${a!==void 0};${e}`,inputDependencies:M},getRunData:()=>({outputs:N,dispatchGroup:R,programUniforms:C}),getShaderSource:T}},ed=(e,t,r,a,n,i,s=void 0,u=void 0)=>{let d=i+n.kvSequenceLength,c=n.nReps?n.nReps:1,m=n.vHiddenSize*c,g=e>1&&a,y=n.kvNumHeads?n.kvNumHeads:n.numHeads,b=g?[n.batchSize,y,d,n.headSize]:void 0,v=[n.batchSize,n.sequenceLength,m],I=12,z={x:Math.ceil(n.vHeadSize/I),y:Math.ceil(n.sequenceLength/I),z:n.batchSize*n.numHeads},S=[{type:12,data:n.sequenceLength},{type:12,data:d},{type:12,data:n.vHeadSize},{type:12,data:n.numHeads},{type:12,data:n.headSize},{type:12,data:m},{type:12,data:i},{type:12,data:n.kvSequenceLength},{type:12,data:c}],k=g&&a&&q.size(a.dims)>0,R=["type","type"];k&&R.push("type"),s&&R.push("type"),u&&R.push("type");let C=[{dims:v,dataType:t.dataType,gpuDataType:0}];g&&C.push({dims:b,dataType:t.dataType,gpuDataType:0});let D=M=>{let N=G("probs",t.dataType,t.dims),T=G("v",r.dataType,r.dims),K=[N,T];k&&K.push(G("past_value",a.dataType,a.dims));let X=s?G("seq_lens",s.dataType,s.dims):void 0;s&&K.push(X);let oe=u?G("total_sequence_length_input",u.dataType,u.dims):void 0;u&&K.push(oe);let ne=[ue("output",t.dataType,v)];g&&ne.push(ue("present_value",t.dataType,b));let H=[{name:"M",type:"u32"},{name:"K",type:"u32"},{name:"N",type:"u32"},{name:"num_heads",type:"u32"},{name:"head_size",type:"u32"},{name:"v_hidden_size",type:"u32"},{name:"past_sequence_length",type:"u32"},{name:"kv_sequence_length",type:"u32"},{name:"n_reps",type:"u32"}];return`
  const TILE_SIZE = ${I}u;
  var<workgroup> tileQ: array<${N.type.value}, ${I*I}>;
  var<workgroup> tileV: array<${N.type.value}, ${I*I}>;
  ${M.registerUniforms(H).declareVariables(...K,...ne)}
  ${M.mainStart([I,I,1])}
   let headIdx = workgroup_id.z % uniforms.num_heads;
   let batchIdx = workgroup_id.z / uniforms.num_heads;
   let kvHeadIdx = ${c===1?"headIdx":"headIdx / uniforms.n_reps"};
   let kv_num_heads = ${c===1?"uniforms.num_heads":"uniforms.num_heads / uniforms.n_reps"};
   let m = global_id.y;
   let n = global_id.x;
   let sequence_length = uniforms.M;
   var total_sequence_length = uniforms.K;
   ${$n(X,oe,!0)}
   let offsetA = workgroup_id.z * uniforms.M * uniforms.K + m * uniforms.K;
   let absKvHeadIdx = batchIdx * kv_num_heads + kvHeadIdx; // kvHeadIdx is relative to the batch
   ${k&&g?"let pastValueOffset = absKvHeadIdx * uniforms.N * uniforms.past_sequence_length + n;":""};
   let vOffset = absKvHeadIdx * uniforms.N * uniforms.kv_sequence_length + n;
   ${g?"let presentValueOffset = absKvHeadIdx * uniforms.N * uniforms.K + n;":""}
   var value = ${N.type.storage}(0);
   for (var w: u32 = 0u; w < uniforms.K; w += TILE_SIZE) {
      if (m < uniforms.M && w + local_id.x < uniforms.K) {
        tileQ[TILE_SIZE * local_id.y + local_id.x] = probs[offsetA + w + local_id.x];
      }
      if (n < uniforms.N && w + local_id.y < uniforms.K) {
        var idx = TILE_SIZE * local_id.y + local_id.x;
        ${k&&g?`
        if (w + local_id.y < past_sequence_length) {
          tileV[idx] = past_value[pastValueOffset + (w + local_id.y) * uniforms.N];
        } else if (w + local_id.y - past_sequence_length < uniforms.kv_sequence_length) {
          tileV[idx] = v[vOffset + (w + local_id.y - past_sequence_length) * uniforms.N];
        }
      `:`
            if (w + local_id.y < uniforms.kv_sequence_length) {
              tileV[idx] = v[vOffset + (w + local_id.y) * uniforms.N];
            }`}
        ${g?`
            if (w + local_id.y < present_sequence_length) {
          present_value[presentValueOffset + (w + local_id.y) * uniforms.N] = tileV[idx];
        }`:""}
      }
     workgroupBarrier();
     for (var k: u32 = 0u; k < TILE_SIZE && w+k < total_sequence_length; k++) {
       value += tileQ[TILE_SIZE * local_id.y + k] * tileV[TILE_SIZE * k + local_id.x];
     }
     workgroupBarrier();
   }

   // we need to transpose output from BNSH_v to BSND_v
   if (m < uniforms.M && n < uniforms.N) {
     let outputIdx = batchIdx * uniforms.M * uniforms.v_hidden_size + m * uniforms.v_hidden_size
       + headIdx * uniforms.N + n;
     output[outputIdx] = value;
   }
  }`};return{name:"AttentionScore",shaderCache:{hint:`${a!==void 0};${e}`,inputDependencies:R},getRunData:()=>({outputs:C,dispatchGroup:z,programUniforms:S}),getShaderSource:D}},Ua=(e,t,r,a,n,i,s,u,d,c,m=void 0,g=void 0)=>{let y=Math.min(e.outputCount,1+(s?1:0)+(u?1:0)),b=y>1?s:void 0,v=y>1?u:void 0,I=y>1?c.pastSequenceLength:0,z=I+c.kvSequenceLength,S=d&&q.size(d.dims)>0?d:void 0,k=[t,r];b&&q.size(b.dims)>0&&k.push(b),S&&k.push(S),m&&k.push(m),g&&k.push(g);let R=e.compute(Jl(y,t,r,b,S,c,I,m,g),{inputs:k,outputs:y>1?[-1,1]:[-1]})[0];e.compute(Ql(R,c.batchSize,c.numHeads,I,c.sequenceLength,z,m,g),{inputs:m&&g?[R,m,g]:[R],outputs:[]});let C=[R,a];v&&q.size(v.dims)>0&&C.push(v),m&&C.push(m),g&&C.push(g),e.compute(ed(y,R,a,v,c,I,m,g),{inputs:C,outputs:y>1?[0,2]:[0]})},td=(e,t)=>{let r=[t.batchSize,t.numHeads,t.sequenceLength,t.headSize],a=t.sequenceLength,n=t.inputHiddenSize,i=t.headSize,s=12,u={x:Math.ceil(t.headSize/s),y:Math.ceil(t.sequenceLength/s),z:t.batchSize*t.numHeads},d=[e.inputs[0],e.inputs[1],e.inputs[2]],c=[{type:12,data:a},{type:12,data:n},{type:12,data:i},{type:12,data:t.numHeads},{type:12,data:t.headSize},{type:12,data:t.hiddenSize},{type:12,data:t.hiddenSize+t.hiddenSize+t.vHiddenSize}],m=g=>{let y=ue("output_q",d[0].dataType,r),b=ue("output_k",d[0].dataType,r),v=ue("output_v",d[0].dataType,r),I=G("input",d[0].dataType,d[0].dims),z=G("weight",d[1].dataType,d[1].dims),S=G("bias",d[2].dataType,d[2].dims),k=I.type.storage,R=[{name:"M",type:"u32"},{name:"K",type:"u32"},{name:"N",type:"u32"},{name:"num_heads",type:"u32"},{name:"head_size",type:"u32"},{name:"hidden_size",type:"u32"},{name:"ldb",type:"u32"}];return`
  const TILE_SIZE = ${s}u;
  var<workgroup> tileInput: array<${k}, ${s*s}>;
  var<workgroup> tileWeightQ: array<${k}, ${s*s}>;
  var<workgroup> tileWeightK: array<${k}, ${s*s}>;
  var<workgroup> tileWeightV: array<${k}, ${s*s}>;
  ${g.registerUniforms(R).declareVariables(I,z,S,y,b,v)}
  ${g.mainStart([s,s,1])}
    let batchIndex = workgroup_id.z / uniforms.num_heads;
    let headNumber = workgroup_id.z % uniforms.num_heads;
    let m = global_id.y;
    let n = global_id.x;

    let inputOffset = batchIndex * (uniforms.M * uniforms.K) + m * uniforms.K;
    let biasOffsetQ = headNumber * uniforms.head_size;
    let biasOffsetK = uniforms.hidden_size + biasOffsetQ;
    let biasOffsetV = uniforms.hidden_size + biasOffsetK;

    var valueQ = ${k}(0);
    var valueK = ${k}(0);
    var valueV = ${k}(0);
    for (var w: u32 = 0u; w < uniforms.K; w += TILE_SIZE) {
      if (m < uniforms.M && w + local_id.x < uniforms.K) {
        tileInput[TILE_SIZE * local_id.y + local_id.x] = input[inputOffset + w + local_id.x];
      }
      if (n < uniforms.N && w + local_id.y < uniforms.K) {
        let offset = n + (w + local_id.y) * uniforms.ldb;
        tileWeightQ[TILE_SIZE * local_id.y + local_id.x] = weight[biasOffsetQ + offset];
        tileWeightK[TILE_SIZE * local_id.y + local_id.x] = weight[biasOffsetK + offset];
        tileWeightV[TILE_SIZE * local_id.y + local_id.x] = weight[biasOffsetV + offset];
      }
      workgroupBarrier();
      for (var k: u32 = 0u; k<TILE_SIZE && w+k < uniforms.K; k++) {
        let inputTileOffset = TILE_SIZE * local_id.y + k;
        let weightTileOffset = TILE_SIZE * k + local_id.x;
        valueQ += tileInput[inputTileOffset] * tileWeightQ[weightTileOffset];
        valueK += tileInput[inputTileOffset] * tileWeightK[weightTileOffset];
        valueV += tileInput[inputTileOffset] * tileWeightV[weightTileOffset];
      }

      workgroupBarrier();
    }

    let headOffset = (m * uniforms.N + n) % uniforms.head_size;
    valueQ += bias[headOffset + biasOffsetQ];
    valueK += bias[headOffset + biasOffsetK];
    valueV += bias[headOffset + biasOffsetV];

    let offset = workgroup_id.z * uniforms.M * uniforms.N;
    if (m < uniforms.M && n < uniforms.N) {
      let outputIdx = offset + m * uniforms.N + n;
      output_q[outputIdx] = valueQ;
      output_k[outputIdx] = valueK;
      output_v[outputIdx] = valueV;
    }
  }`};return e.compute({name:"AttentionPrepare",shaderCache:{inputDependencies:["type","type","type"]},getRunData:()=>({outputs:[{dims:r,dataType:e.inputs[0].dataType,gpuDataType:0},{dims:r,dataType:e.inputs[0].dataType,gpuDataType:0},{dims:r,dataType:e.inputs[0].dataType,gpuDataType:0}],dispatchGroup:u,programUniforms:c}),getShaderSource:m},{inputs:d,outputs:[-1,-1,-1]})},Wf=(e,t)=>{let r=Xl(e.inputs,t),[a,n,i]=td(e,r);return Ua(e,a,n,i,e.inputs[4],void 0,void 0,void 0,e.inputs[5],r)}}),I_=Z(()=>{"use strict";xt(),ge(),ve(),tt(),be(),rd=(e,t)=>{if(!e||e.length!==5)throw new Error("BatchNormalization requires 5 inputs");let r=(a,n,i)=>{let s=n.length;if(s!==a.length)throw new Error(`${i}: num dimensions != ${s}`);n.forEach((u,d)=>{if(u!==a[d])throw new Error(`${i}: dim[${d}] do not match`)})};if(e[0].dims.length>1){let a=t.format==="NHWC"?t.spatial?e[0].dims.slice(-1):e[0].dims.slice(-1).concat(e[0].dims.slice(1,e[0].dims.length-1)):e[0].dims.slice(1,t.spatial?2:void 0);r(e[1].dims,a,"Invalid input scale"),r(e[2].dims,a,"Invalid input B"),r(e[3].dims,a,"Invalid input mean"),r(e[4].dims,a,"Invalid input var")}else r(e[1].dims,[1],"Invalid input scale"),r(e[2].dims,[1],"Invalid input B"),r(e[3].dims,[1],"Invalid input mean"),r(e[4].dims,[1],"Invalid input var")},ad=(e,t)=>{let{epsilon:r,spatial:a,format:n}=t,i=e[0].dims,s=a?et(i[i.length-1]):1,u=n==="NHWC"&&i.length>1?s:1,d=q.size(i)/s,c=a,m=c?i.length:i,g=G("x",e[0].dataType,e[0].dims,s),y=G("scale",e[1].dataType,e[1].dims,u),b=G("bias",e[2].dataType,e[2].dims,u),v=G("inputMean",e[3].dataType,e[3].dims,u),I=G("inputVar",e[4].dataType,e[4].dims,u),z=ue("y",e[0].dataType,m,s),S=()=>{let R="";if(a)R=`let cOffset = ${i.length===1?"0u":n==="NHWC"?`outputIndices[${i.length-1}] / ${s}`:"outputIndices[1]"};`;else if(n==="NCHW")R=`
            ${z.indicesSet("outputIndices","0","0")}
            let cOffset = ${z.indicesToOffset("outputIndices")};`;else{R=`var cIndices = ${y.type.indices}(0);
                       cIndices[0] = outputIndices[${i.length-1}];`;for(let C=1;C<y.rank;C++)R+=`cIndices[${C}] = outputIndices[${C}];`;R+=`let cOffset = ${y.indicesToOffset("cIndices")};`}return R},k=R=>`
  const epsilon = ${r};
  ${R.registerUniform("outputSize","u32").declareVariables(g,y,b,v,I,z)}
  ${R.mainStart()}
  ${R.guardAgainstOutOfBoundsWorkgroupSizes("uniforms.outputSize")}
    var outputIndices = ${z.offsetToIndices(`global_idx * ${s}`)};
    ${S()}
    let scale = ${y.getByOffset("cOffset")};
    let bias = ${b.getByOffset("cOffset")};
    let inputMean = ${v.getByOffset("cOffset")};
    let inputVar = ${I.getByOffset("cOffset")};
    let x = ${g.getByOffset("global_idx")};
    let value = (x - inputMean) * inverseSqrt(inputVar + epsilon) * scale + bias;
    ${z.setByOffset("global_idx","value")}
  }`;return{name:"BatchNormalization",shaderCache:{hint:`${t.epsilon}_${t.format}_${a}_${s}`,inputDependencies:c?["rank","type","type","type","type"]:void 0},getShaderSource:k,getRunData:()=>({outputs:[{dims:e[0].dims,dataType:e[0].dataType}],dispatchGroup:{x:Math.ceil(d/64)},programUniforms:c?[{type:12,data:d},...ce(i)]:[{type:12,data:d}]})}},nd=e=>Le(e),Gf=(e,t)=>{let{inputs:r,outputCount:a}=e,n=nd({...t,outputCount:a});if(Xe.webgpu.validateInputContent&&rd(r,n),t.trainingMode)throw new Error("BatchNormalization trainingMode is not supported yet.");e.compute(ad(r,n))}}),z_=Z(()=>{"use strict";ve(),be(),id=e=>{if(e[0].dims.length!==3)throw new Error("input should have 3 dimensions");if(![320,640,1280].includes(e[0].dims[2]))throw new Error("number of channels should be 320, 640 or 1280");if(e[1].dims.length!==1)throw new Error("bias is expected to have 1 dimensions");if(e[0].dims[2]!==e[1].dims[0])throw new Error("last dimension of input and bias are not the same")},sd=e=>{let t=e[0].dims,r=e[0].dims[2],a=q.size(t)/4,n=e[0].dataType,i=G("input",n,t,4),s=G("bias",n,[r],4),u=G("residual",n,t,4),d=ue("output",n,t,4);return{name:"BiasAdd",getRunData:()=>({outputs:[{dims:t,dataType:e[0].dataType}],dispatchGroup:{x:Math.ceil(a/64)}}),getShaderSource:c=>`
  const channels = ${r}u / 4;
  ${c.declareVariables(i,s,u,d)}

  ${c.mainStart()}
    ${c.guardAgainstOutOfBoundsWorkgroupSizes(a)}
    let value = ${i.getByOffset("global_idx")}
      + ${s.getByOffset("global_idx % channels")} + ${u.getByOffset("global_idx")};
    ${d.setByOffset("global_idx","value")}
  }`}},Vf=e=>{id(e.inputs),e.compute(sd(e.inputs))}}),io=Z(()=>{"use strict";ge(),ve(),tt(),be(),od=(e,t,r,a,n,i,s)=>{let u=Math.ceil(t/4),d="";typeof n=="string"?d=`${n}(a)`:d=n("a");let c=G("inputData",r,[u],4),m=ue("outputData",a,[u],4),g=[{name:"vec_size",type:"u32"}];return s&&g.push(...s),`
      ${e.registerUniforms(g).declareVariables(c,m)}

  ${i??""}

  ${e.mainStart()}
    ${e.guardAgainstOutOfBoundsWorkgroupSizes("uniforms.vec_size")}

    let a = ${c.getByOffset("global_idx")};
    ${m.setByOffset("global_idx",d)}
  }`},Ne=(e,t,r,a,n,i=e.dataType,s,u)=>{let d=[{type:12,data:Math.ceil(q.size(e.dims)/4)}];return s&&d.push(...s),{name:t,shaderCache:{hint:n,inputDependencies:["type"]},getShaderSource:c=>od(c,q.size(e.dims),e.dataType,i,r,a,u),getRunData:c=>({outputs:[{dims:e.dims,dataType:i}],dispatchGroup:{x:Math.ceil(q.size(c[0].dims)/64/4)},programUniforms:d})}},Hf=e=>{e.compute(Ne(e.inputs[0],"Abs","abs"))},jf=e=>{e.compute(Ne(e.inputs[0],"Acos","acos"))},Kf=e=>{e.compute(Ne(e.inputs[0],"Acosh","acosh"))},Zf=e=>{e.compute(Ne(e.inputs[0],"Asin","asin"))},Yf=e=>{e.compute(Ne(e.inputs[0],"Asinh","asinh"))},Xf=e=>{e.compute(Ne(e.inputs[0],"Atan","atan"))},Qf=e=>{e.compute(Ne(e.inputs[0],"Atanh","atanh"))},Jf=e=>Le(e),em=(e,t)=>{let r;switch(t.to){case 10:r="vec4<f16>";break;case 1:r="vec4<f32>";break;case 12:r="vec4<u32>";break;case 6:r="vec4<i32>";break;case 9:r="vec4<bool>";break;default:throw new RangeError(`not supported type (specified in attribute 'to' from 'Cast' operator): ${t.to}`)}e.compute(Ne(e.inputs[0],"Cast",r,void 0,t.cacheKey,t.to))},ud=e=>{let t,r,a=e.length>=2&&e[1].data!==0,n=e.length>=3&&e[2].data!==0;switch(e[0].dataType){case 1:t=a?e[1].getFloat32Array()[0]:-34028234663852886e22,r=n?e[2].getFloat32Array()[0]:34028234663852886e22;break;case 10:t=a?e[1].getUint16Array()[0]:64511,r=n?e[2].getUint16Array()[0]:31743;break;default:throw new Error("Unsupport data type")}return Le({min:t,max:r})},tm=(e,t)=>{let r=t||ud(e.inputs),a=it(e.inputs[0].dataType);e.compute(Ne(e.inputs[0],"Clip",n=>`clamp(${n}, vec4<${a}>(uniforms.min), vec4<${a}>(uniforms.max))`,void 0,r.cacheKey,void 0,[{type:e.inputs[0].dataType,data:r.min},{type:e.inputs[0].dataType,data:r.max}],[{name:"min",type:a},{name:"max",type:a}]),{inputs:[0]})},rm=e=>{e.compute(Ne(e.inputs[0],"Ceil","ceil"))},am=e=>{e.compute(Ne(e.inputs[0],"Cos","cos"))},nm=e=>{e.compute(Ne(e.inputs[0],"Cosh","cosh"))},Da=e=>Le(e),im=(e,t)=>{let r=it(e.inputs[0].dataType);e.compute(Ne(e.inputs[0],"Elu",a=>`elu_vf32(${a})`,`
  const elu_alpha_ = ${r}(${t.alpha});

  fn elu_f32(a: ${r}) -> ${r} {
  return select((exp(a) - 1.0) * elu_alpha_, a, a >= 0.0);
  }

  fn elu_vf32(v: vec4<${r}>) -> vec4<${r}> {
  return vec4(elu_f32(v.x), elu_f32(v.y), elu_f32(v.z), elu_f32(v.w));
  }`,t.cacheKey))},An=(e="f32")=>`
const r0: ${e} = 0.3275911;
const r1: ${e} = 0.254829592;
const r2: ${e} = -0.284496736;
const r3: ${e} = 1.421413741;
const r4: ${e} = -1.453152027;
const r5: ${e} = 1.061405429;

fn erf_vf32(v: vec4<${e}>) -> vec4<${e}> {
  let absv = abs(v);
  let x = 1.0 / (1.0 + r0 * absv);
  return sign(v) * (1.0 - ((((r5 * x + r4) * x + r3) * x + r2) * x + r1) * x * exp(-absv * absv));
}`,sm=e=>{let t=it(e.inputs[0].dataType);e.compute(Ne(e.inputs[0],"Erf",r=>`erf_vf32(${r})`,An(t)))},om=e=>{e.compute(Ne(e.inputs[0],"Exp","exp"))},um=e=>{e.compute(Ne(e.inputs[0],"Floor","floor"))},lm=e=>{let t=it(e.inputs[0].dataType);e.compute(Ne(e.inputs[0],"Gelu",r=>`0.5 * ${r} * (1.0 + erf_vf32(${r} * 0.7071067811865475))`,An(t)))},dm=(e,t)=>{let r=it(e.inputs[0].dataType);e.compute(Ne(e.inputs[0],"LeakyRelu",a=>`select(leaky_relu_alpha_ * ${a}, ${a}, ${a} >= vec4<${r}>(0.0))`,`const leaky_relu_alpha_ = ${r}(${t.alpha});`,t.cacheKey))},pm=e=>{e.compute(Ne(e.inputs[0],"Not",t=>`!${t}`))},cm=e=>{e.compute(Ne(e.inputs[0],"Neg",t=>`-${t}`))},fm=e=>{e.compute(Ne(e.inputs[0],"Reciprocal",t=>`1.0/${t}`))},mm=e=>{let t=it(e.inputs[0].dataType);e.compute(Ne(e.inputs[0],"Relu",r=>`select(vec4<${t}>(0.0), ${r}, ${r} > vec4<${t}>(0.0))`))},hm=e=>{e.compute(Ne(e.inputs[0],"Sigmoid",t=>`(1.0 / (1.0 + exp(-${t})))`))},gm=e=>Le(e),_m=(e,t)=>{let r=it(e.inputs[0].dataType);e.compute(Ne(e.inputs[0],"HardSigmoid",a=>`max(vec4<${r}>(0.0), min(vec4<${r}>(1.0), ${t.alpha} * ${a} + vec4<${r}>(${t.beta})))`,void 0,t.cacheKey))},ym=e=>{let t=it(e.inputs[0].dataType);e.compute(Ne(e.inputs[0],"HardSwish",r=>`${r} * max(vec4<${t}>(0.0), min(vec4<${t}>(1.0), vec4<${t}>(${t}(1.0 / 6.0)) * ${r} + vec4<${t}>(0.5)))`))},wm=e=>{e.compute(Ne(e.inputs[0],"Sin","sin"))},vm=e=>{e.compute(Ne(e.inputs[0],"Sinh","sinh"))},bm=e=>{e.compute(Ne(e.inputs[0],"Sqrt","sqrt"))},$m=e=>{e.compute(Ne(e.inputs[0],"Tan","tan"))},Gi=e=>`sign(${e}) * (1 - exp(-2 * abs(${e}))) / (1 + exp(-2 * abs(${e})))`,xm=e=>{e.compute(Ne(e.inputs[0],"Tanh",Gi))},Cs=(e="f32")=>`
const fast_gelu_a: ${e} = 0.5;
const fast_gelu_b: ${e} = 0.7978845608028654;
const fast_gelu_c: ${e} = 0.035677408136300125;

fn tanh_v(v: vec4<${e}>) -> vec4<${e}> {
  return ${Gi("v")};
}
`,As=e=>`(fast_gelu_a + fast_gelu_a * tanh_v(${e} * (fast_gelu_c * ${e} * ${e} + fast_gelu_b))) * ${e}`,km=e=>{let t=it(e.inputs[0].dataType);e.compute(Ne(e.inputs[0],"FastGelu",As,Cs(t),void 0,e.inputs[0].dataType))},Sm=(e,t)=>{let r=it(e.inputs[0].dataType);return e.compute(Ne(e.inputs[0],"ThresholdedRelu",a=>`select(vec4<${r}>(0.0), ${a}, ${a} > thresholded_relu_alpha_)`,`const thresholded_relu_alpha_ = vec4<${r}>(${t.alpha});`,t.cacheKey)),0},Em=e=>{e.compute(Ne(e.inputs[0],"Log","log"))},ld=(e,t)=>`
const alpha = vec4<${e}>(${t});
const one = ${e}(1.0);
const zero = ${e}(0.0);

fn quick_gelu_impl(x: vec4<${e}>) -> vec4<${e}> {
  let v = x *alpha;
  var x1 : vec4<${e}>;
  for (var i = 0; i < 4; i = i + 1) {
    if (v[i] >= zero) {
      x1[i] = one / (one + exp(-v[i]));
    } else {
      x1[i] = one - one / (one + exp(v[i]));
    }
  }
  return x * x1;
}
`,dd=e=>`quick_gelu_impl(${e})`,Tm=(e,t)=>{let r=it(e.inputs[0].dataType);e.compute(Ne(e.inputs[0],"QuickGelu",dd,ld(r,t.alpha),t.cacheKey,e.inputs[0].dataType))}}),C_=Z(()=>{"use strict";ve(),be(),io(),pd=e=>{if(e[0].dims.length!==3)throw new Error("input should have 3 dimensions");if(![2560,5120,10240].includes(e[0].dims[2]))throw new Error("hidden state should be 2560, 5120 or 10240");if(e[1].dims.length!==1)throw new Error("bias is expected to have 1 dimensions");if(e[0].dims[2]!==e[1].dims[0])throw new Error("last dimension of input and bias are not the same")},cd=e=>{let t=e[0].dims.slice();t[2]=t[2]/2;let r=G("input",e[0].dataType,e[0].dims,4),a=G("bias",e[0].dataType,[e[0].dims[2]],4),n=ue("output",e[0].dataType,t,4),i=q.size(t)/4,s=st(e[0].dataType);return{name:"BiasSplitGelu",getRunData:()=>({outputs:[{dims:t,dataType:e[0].dataType}],dispatchGroup:{x:Math.ceil(i/64)}}),getShaderSource:u=>`
  const M_SQRT2 = sqrt(2.0);
  const halfChannels = ${e[0].dims[2]/4/2}u;

  ${u.declareVariables(r,a,n)}

  ${An(s)}

  ${u.mainStart()}
    ${u.guardAgainstOutOfBoundsWorkgroupSizes(i)}
    let biasIdx = global_idx % halfChannels;
    let batchIndex = global_idx / halfChannels;
    let inputOffset = biasIdx + batchIndex * halfChannels * 2;
    let valueLeft = input[inputOffset] + bias[biasIdx];
    let valueRight = input[inputOffset + halfChannels] + bias[biasIdx + halfChannels];
    let geluRight = valueRight * 0.5 * (erf_vf32(valueRight / M_SQRT2) + 1);

    ${n.setByOffset("global_idx","valueLeft * geluRight")}
  }`}},Im=e=>{pd(e.inputs),e.compute(cd(e.inputs))}}),A_=Z(()=>{"use strict";ge(),ve(),be(),fd=(e,t,r,a,n,i,s,u,d,c,m,g)=>{let y,b;typeof u=="string"?y=b=(k,R)=>`${u}((${k}),(${R}))`:typeof u=="function"?y=b=u:(y=u.scalar,b=u.vector);let v=ue("outputData",m,a.length,4),I=G("aData",d,t.length,4),z=G("bData",c,r.length,4),S;if(n)if(i){let k=q.size(t)===1,R=q.size(r)===1,C=t.length>0&&t[t.length-1]%4===0,D=r.length>0&&r[r.length-1]%4===0;k||R?S=v.setByOffset("global_idx",b(k?`${I.type.value}(${I.getByOffset("0")}.x)`:I.getByOffset("global_idx"),R?`${z.type.value}(${z.getByOffset("0")}.x)`:z.getByOffset("global_idx"))):S=`
            let outputIndices = ${v.offsetToIndices("global_idx * 4u")};
            let offsetA = ${I.broadcastedIndicesToOffset("outputIndices",v)};
            let offsetB = ${z.broadcastedIndicesToOffset("outputIndices",v)};
            ${v.setByOffset("global_idx",b(s||C?I.getByOffset("offsetA / 4u"):`${I.type.value}(${I.getByOffset("offsetA / 4u")}[offsetA % 4u])`,s||D?z.getByOffset("offsetB / 4u"):`${z.type.value}(${z.getByOffset("offsetB / 4u")}[offsetB % 4u])`))}
          `}else S=v.setByOffset("global_idx",b(I.getByOffset("global_idx"),z.getByOffset("global_idx")));else{if(!i)throw new Error("no necessary to use scalar implementation for element-wise binary op implementation.");let k=(R,C,D="")=>{let M=`aData[indexA${C}][componentA${C}]`,N=`bData[indexB${C}][componentB${C}]`;return`
            let outputIndices${C} = ${v.offsetToIndices(`global_idx * 4u + ${C}u`)};
            let offsetA${C} = ${I.broadcastedIndicesToOffset(`outputIndices${C}`,v)};
            let offsetB${C} = ${z.broadcastedIndicesToOffset(`outputIndices${C}`,v)};
            let indexA${C} = offsetA${C} / 4u;
            let indexB${C} = offsetB${C} / 4u;
            let componentA${C} = offsetA${C} % 4u;
            let componentB${C} = offsetB${C} % 4u;
            ${R}[${C}] = ${D}(${y(M,N)});
          `};m===9?S=`
            var data = vec4<u32>(0);
            ${k("data",0,"u32")}
            ${k("data",1,"u32")}
            ${k("data",2,"u32")}
            ${k("data",3,"u32")}
            outputData[global_idx] = dot(vec4<u32>(0x1, 0x100, 0x10000, 0x1000000), vec4<u32>(data));`:S=`
            ${k("outputData[global_idx]",0)}
            ${k("outputData[global_idx]",1)}
            ${k("outputData[global_idx]",2)}
            ${k("outputData[global_idx]",3)}
          `}return`
        ${e.registerUniform("vec_size","u32").declareVariables(I,z,v)}

        ${g??""}

        ${e.mainStart()}
        ${e.guardAgainstOutOfBoundsWorkgroupSizes("uniforms.vec_size")}
        ${S}
      }`},md=(e,t,r,a,n,i,s=r.dataType)=>{let u=r.dims.map(Number),d=a.dims.map(Number),c=!q.areEqual(u,d),m=u,g=q.size(u),y=!1,b=!1,v=[c];if(c){let I=ea.calcShape(u,d,!1);if(!I)throw new Error("Can't perform binary op on the given tensors");m=I.slice(),g=q.size(m);let z=q.size(u)===1,S=q.size(d)===1,k=u.length>0&&u[u.length-1]%4===0,R=d.length>0&&d[d.length-1]%4===0;v.push(z),v.push(S),v.push(k),v.push(R);let C=1;for(let D=1;D<m.length;D++){let M=u[u.length-D],N=d[d.length-D];if(M===N)C*=M;else break}C%4===0?(b=!0,y=!0):(z||S||k||R)&&(y=!0)}else y=!0;return v.push(y),{name:e,shaderCache:{hint:t+v.map(I=>I.toString()).join("_"),inputDependencies:["rank","rank"]},getShaderSource:I=>fd(I,u,d,m,y,c,b,n,r.dataType,a.dataType,s,i),getRunData:()=>({outputs:[{dims:m,dataType:s}],dispatchGroup:{x:Math.ceil(g/64/4)},programUniforms:[{type:12,data:Math.ceil(q.size(m)/4)},...ce(u,d,m)]})}},Pt=(e,t,r,a,n,i)=>{e.compute(md(t,n??"",e.inputs[0],e.inputs[1],r,a,i))},zm=e=>{Pt(e,"Add",(t,r)=>`${t}+${r}`)},Cm=e=>{Pt(e,"Div",(t,r)=>`${t}/${r}`)},Am=e=>{Pt(e,"Equal",{scalar:(t,r)=>`u32(${t}==${r})`,vector:(t,r)=>`vec4<u32>(${t}==${r})`},void 0,void 0,9)},Rm=e=>{Pt(e,"Mul",(t,r)=>`${t}*${r}`)},Om=e=>{let t=G("input",e.inputs[0].dataType,e.inputs[0].dims).type.value;Pt(e,"Pow",{scalar:(r,a)=>`pow_custom(${r},${a})`,vector:(r,a)=>`pow_vector_custom(${r},${a})`},`
    fn pow_custom(a : ${t}, b : ${t}) -> ${t} {
      if (b == ${t}(0.0)) {
        return ${t}(1.0);
      } else if (a < ${t}(0.0) && f32(b) != floor(f32(b))) {
        return ${t}(pow(f32(a), f32(b))); // NaN
      }
      return select(sign(a), ${t}(1.0), round(f32(abs(b) % ${t}(2.0))) != 1.0) * ${t}(${t==="i32"?"round":""}(pow(f32(abs(a)), f32(b))));
    }
    fn pow_vector_custom(a : vec4<${t}>, b : vec4<${t}>) -> vec4<${t}> {
      // TODO: implement vectorized pow
      return vec4<${t}>(pow_custom(a.x, b.x), pow_custom(a.y, b.y), pow_custom(a.z, b.z), pow_custom(a.w, b.w));
    }
      `)},Dm=e=>{Pt(e,"Sub",(t,r)=>`${t}-${r}`)},Bm=e=>{Pt(e,"Greater",{scalar:(t,r)=>`u32(${t}>${r})`,vector:(t,r)=>`vec4<u32>(${t}>${r})`},void 0,void 0,9)},Mm=e=>{Pt(e,"Less",{scalar:(t,r)=>`u32(${t}<${r})`,vector:(t,r)=>`vec4<u32>(${t}<${r})`},void 0,void 0,9)},Nm=e=>{Pt(e,"GreaterOrEqual",{scalar:(t,r)=>`u32(${t}>=${r})`,vector:(t,r)=>`vec4<u32>(${t}>=${r})`},void 0,void 0,9)},Pm=e=>{Pt(e,"LessOrEqual",{scalar:(t,r)=>`u32(${t}<=${r})`,vector:(t,r)=>`vec4<u32>(${t}<=${r})`},void 0,void 0,9)}}),R_=Z(()=>{"use strict";ge(),ve(),tt(),be(),hd=(e,t)=>{if(!e||e.length<1)throw new Error("too few inputs");let r=0,a=e[r],n=a.dataType,i=a.dims.length;e.forEach((s,u)=>{if(u!==r){if(s.dataType!==n)throw new Error("input tensors should be one type");if(s.dims.length!==i)throw new Error("input tensors should have the same shape");s.dims.forEach((d,c)=>{if(c!==t&&d!==a.dims[c])throw new Error("non concat dimensions must match")})}})},gd=(e,t,r,a,n=0)=>{let i=e.reduce((S,k)=>S+q.size(k.dims),0),s=new Array(e.length),u=new Array(e.length),d=new Array(e.length),c=0,m=n,g=[],y=[],b=[{type:12,data:i}];for(let S=0;S<e.length;++S)s[S]=c,u[S]=m,c+=q.size(e[S].dims),m+=e[S].dims[t],y.push(e[S].dims.length),d[S]=G(`input${S}`,a,y[S]),g.push("rank"),b.push({type:12,data:s[S]}),b.push({type:12,data:u[S]});for(let S=0;S<e.length;++S)b.push(...ce(e[S].dims));b.push(...ce(r));let v=ue("output",a,r.length),I=d.map((S,k)=>{let R=`
        let inputOffset = ${`global_idx - uniforms.inputOffset${k}`};
        var outputIndices = ${S.offsetToIndices("inputOffset")};
        ${v.indicesGet("outputIndices",t)} += uniforms.outputAxisOffset${k};
        ${v.setByIndices("outputIndices",S.getByOffset("inputOffset"))}`;return e.length===1?R:k===0?`if (inputIndex == 0u) {${R}}`:k===e.length-1?`else {${R}}`:`else if (inputIndex == ${k}u) {${R}}`}).join(`
`),z=S=>`

  ${(()=>{S.registerUniform("outputSize","u32");for(let k=0;k<e.length;k++)S.registerUniform(`inputOffset${k}`,"u32"),S.registerUniform(`outputAxisOffset${k}`,"u32");return S.declareVariables(...d,v)})()}

  fn calculateInputIndex(global_idx: u32) -> u32 {
    ${d.slice(1).map((k,R)=>`if (global_idx < uniforms.inputOffset${R+1}) {
      return ${R}u;
    }`).join(`
`)}
    return ${e.length-1}u;
  }

  ${S.mainStart()}
    ${S.guardAgainstOutOfBoundsWorkgroupSizes("uniforms.outputSize")}

    let inputIndex = calculateInputIndex(global_idx);
    ${I}
  }`;return{name:"Concat",shaderCache:{hint:`${t}`,inputDependencies:g},getRunData:()=>({outputs:[{dims:r,dataType:a}],dispatchGroup:{x:Math.ceil(i/64)},programUniforms:b}),getShaderSource:z}},Um=(e,t)=>{let r=e.inputs,a=r[0].dims,n=q.normalizeAxis(t.axis,a.length);hd(r,n);let i=a.slice();i[n]=r.reduce((c,m)=>c+(m.dims.length>n?m.dims[n]:0),0);let s=r.filter(c=>q.size(c.dims)>0);if(s.length===0){e.output(0,i);return}let u=e.deviceLimits.maxStorageBuffersPerShaderStage-1,d=0;for(let c=0;c<s.length;c+=u){let m=s.slice(c,c+u);e.compute(gd(m,n,i,r[0].dataType,d),{inputs:m,outputs:[0]}),d+=m.reduce((g,y)=>g+y.dims[n],0)}},Lm=e=>Le({axis:e.axis})}),Lr=Z(()=>{"use strict";ge(),ve(),Mr=(e,t,r="f32")=>{switch(e.activation){case"Relu":return`value = max(value, ${t}(0.0));`;case"Sigmoid":return`value = (${t}(1.0) / (${t}(1.0) + exp(-value)));`;case"Clip":return`value = clamp(value, ${t}(${r}(uniforms.clip_min)), ${t}(${r}(uniforms.clip_max)));`;case"HardSigmoid":return`value = max(${t}(0.0), min(${t}(1.0), ${r}(uniforms.alpha) * value + ${r}(uniforms.beta)));`;case"LeakyRelu":return`value = select(${r}(uniforms.alpha) * value, value, value >= ${t}(0.0));`;case"Tanh":return`let e2x = exp(-2.0 * abs(value));
              value = sign(value) * (1.0 - e2x) / (1.0 + e2x);
        `;case"":return"";default:throw new Error(`Unsupported activation ${e.activation}`)}},Nr=(e,t)=>{e.activation==="Clip"?t.push({type:1,data:e.clipMax},{type:1,data:e.clipMin}):e.activation==="HardSigmoid"?t.push({type:1,data:e.alpha},{type:1,data:e.beta}):e.activation==="LeakyRelu"&&t.push({type:1,data:e.alpha})},Pr=(e,t)=>{e.activation==="Clip"?t.push({name:"clip_max",type:"f32"},{name:"clip_min",type:"f32"}):e.activation==="HardSigmoid"?t.push({name:"alpha",type:"f32"},{name:"beta",type:"f32"}):e.activation==="LeakyRelu"&&t.push({name:"alpha",type:"f32"})},so=e=>{let t=e?.activation||"";if(t==="HardSigmoid"){let[r,a]=e?.activation_params||[.2,.5];return{activation:t,alpha:r,beta:a}}else if(t==="Clip"){let[r,a]=e?.activation_params||[pf,cf];return{activation:t,clipMax:a,clipMin:r}}else if(t==="LeakyRelu"){let[r]=e?.activation_params||[.01];return{activation:t,alpha:r}}return{activation:t}}}),oo=Z(()=>{"use strict";ut=(e,t)=>{switch(e){case 1:return t;case 2:return`vec2<${t}>`;case 3:return`vec3<${t}>`;case 4:return`vec4<${t}>`;default:throw new Error(`${e}-component is not supported.`)}},Fm=e=>`
      ${e?"value = value + getBiasByOutputCoords(coords);":""}
      `}),O_=Z(()=>{"use strict";qm=e=>`
fn getIndexFromCoords4D(coords : vec4<i32>, shape : vec4<i32>) -> i32 {
  return dot(coords, vec4<i32>(
      shape.y * shape.z * shape.w, shape.z * shape.w, shape.w, 1));
}
fn getOutputIndexFromCoords(coords : vec4<i32>) -> i32 {
  return dot(coords, vec4<i32>(
    i32(${e}.x), i32(${e}.y), i32(${e}.z), 1));
}
`}),lo=Z(()=>{"use strict";ge(),ve(),be(),Lr(),Ma=(e,t,r,a,n)=>{let i=a-r;return`
      ${Array.from({length:r}).map((s,u)=>`
      if (${de(t.shape,u,t.rank)} != 1) {
        ${t.indicesSet(e,u,de(n,u+i,a))}
      } else {
        ${t.indicesSet(e,u,0)}
      }`).join("")}
`},uo=(e,t,r,a,n=!1,i)=>{let s=e[0].dims,u=e[1].dims,d=s[s.length-2],c=u[u.length-1],m=s[s.length-1],g=et(c),y=et(m),b=et(d),v=q.size(r)/g/b,I=e.length>2,z=a?a.slice(0,-2):r.slice(0,-2),S=[q.size(z),d,c],k=[{type:12,data:v},{type:12,data:d},{type:12,data:c},{type:12,data:m}];Nr(t,k),k.push(...ce(z,s,u)),I&&k.push(...ce(e[2].dims)),k.push(...ce(S));let R=C=>{let D=ro("batch_dims",e[0].dataType,z.length),M=G("a",e[0].dataType,s.length,y),N=G("b",e[1].dataType,u.length,g),T=ue("output",e[0].dataType,S.length,g),K=st(T.type.tensor),X=Mr(t,T.type.value,K),oe=[M,N],ne="";if(I){let L=n?g:1;oe.push(G("bias",e[2].dataType,e[2].dims.length,L)),ne=`${n?`value += bias[col / ${L}];`:`value += ${T.type.value}(bias[row + i]);`}`}let H=[{name:"output_size",type:"u32"},{name:"M",type:"u32"},{name:"N",type:"u32"},{name:"K",type:"u32"}];Pr(t,H);let ee=()=>{let L=`var a_data: ${M.type.value};`;for(let Q=0;Q<y;Q++)L+=`
              let b_data${Q} = b[(b_offset + (k + ${Q}) * uniforms.N + col) / ${g}];`;for(let Q=0;Q<b;Q++){L+=`a_data = a[(a_offset + (row + ${Q}) * uniforms.K + k) / ${y}];`;for(let Y=0;Y<y;Y++)L+=`
            values[${Q}] = fma(${N.type.value}(a_data${y===1?"":`[${Y}]`}), b_data${Y}, values[${Q}]);
`}return L};return`
  ${C.registerUniforms(H).registerInternalVariables(D).declareVariables(...oe,T)}
  ${C.mainStart()}
    ${C.guardAgainstOutOfBoundsWorkgroupSizes("uniforms.output_size")}
    let col = (global_idx % (uniforms.N / ${g})) * ${g};
    var index1 = global_idx / (uniforms.N / ${g});
    let stride1 = uniforms.M / ${b};
    let row = (index1 % stride1) * ${b};
    let batch = index1 / stride1;

    ${r.length===2?"":`let batch_indices = ${D.offsetToIndices("batch")};`}

    var a_indices: ${M.type.indices};
    ${Ma("a_indices",M,M.rank-2,D.rank,"batch_indices")}
    ${M.indicesSet("a_indices",M.rank-2,0)}
    ${M.indicesSet("a_indices",M.rank-1,0)}
    let a_offset = ${M.indicesToOffset("a_indices")};

    var b_indices: ${N.type.indices};
    ${Ma("b_indices",N,N.rank-2,D.rank,"batch_indices")}
    ${N.indicesSet("b_indices",N.rank-2,0)}
    ${N.indicesSet("b_indices",N.rank-1,0)}
    let b_offset = ${N.indicesToOffset("b_indices")};
    var values: array<${T.type.value}, ${b}>;
    for (var k: u32 = 0u; k < uniforms.K; k = k + ${y}) {
      ${ee()}
    }
    for (var i = 0u; i < ${b}u; i++) {
      var value = values[i];
      ${ne}
      ${X}
      let cur_indices = ${T.type.indices}(batch, row + i, col);
      let offset = ${T.indicesToOffset("cur_indices")};
      ${T.setByOffset(`offset / ${g}`,"value")};
    }
  }
  `};return{name:"MatMulNaive",shaderCache:{hint:`${t.activation};${g};${y};${b};${n}`,inputDependencies:I?["rank","rank","rank"]:["rank","rank"]},getRunData:()=>({outputs:[{dims:i?i(r):r,dataType:e[0].dataType}],dispatchGroup:{x:Math.ceil(v/64)},programUniforms:k}),getShaderSource:R}}}),po=Z(()=>{"use strict";ge(),ve(),be(),Lr(),lo(),oo(),_d=(e,t)=>e?`
        mm_Asub[inputRow][inputCol] = mm_readA(batch,
          kStart + inputRow,
          globalRowStart / innerElementSize + inputCol${t?", batchIndices":""});
        `:`
        mm_Asub[inputRow][inputCol] = mm_readA(batch,
          globalRow + innerRow,
          kStart / innerElementSize + inputCol${t?", batchIndices":""});
        `,yd=(e,t)=>e?`
        let ACached0 = mm_Asub[k * innerElementSize][localRow];
        let ACached1 = mm_Asub[k * innerElementSize + 1][localRow];
        let ACached2 = mm_Asub[k * innerElementSize + 2][localRow];
        ${t===3?"":"let ACached3 = mm_Asub[k * innerElementSize + 3][localRow];"}
        for (var i = 0; i < rowPerThread; i = i + 1) {
          acc[i] = BCached0 * ACached0[i] + acc[i];
          acc[i] = BCached1 * ACached1[i] + acc[i];
          acc[i] = BCached2 * ACached2[i] + acc[i];
          ${t===3?"":"acc[i] = BCached3 * ACached3[i] + acc[i];"}
        }`:`
        for (var i = 0; i < rowPerThread; i = i + 1) {
          let ACached = mm_Asub[tileRow + i][k];
          acc[i] = BCached0 * ACached.x + acc[i];
          acc[i] = BCached1 * ACached.y + acc[i];
          acc[i] = BCached2 * ACached.z + acc[i];
          ${t===3?"":"acc[i] = BCached3 * ACached.w + acc[i];"}
        }`,Rs=(e,t,r="f32",a,n=!1,i=32,s=!1,u=32)=>{let d=t[1]*e[1],c=t[0]*e[0],m=n?d:i,g=n?i:d,y=m/t[0],b=i/t[1];if(!((n&&y===4&&e[1]===4||!n&&(y===3||y===4))&&m%t[0]===0&&i%t[1]===0&&e[0]===4))throw new Error(`If transposeA ${n} is true, innerElementSize ${y} and workPerThread[1] ${e[1]} must be 4.
      Otherwise, innerElementSize ${y} must be 3 or 4.
  tileAWidth ${m} must be divisible by workgroupSize[0]${t[0]}. tileInner ${i} must be divisible by workgroupSize[1] ${t[1]}. colPerThread ${e[0]} must be 4.`);return`
var<workgroup> mm_Asub: array<array<vec${y}<${r}>, ${m/y}>, ${g}>;
var<workgroup> mm_Bsub: array<array<vec4<${r}>, ${c/e[0]}>, ${i}>;

const rowPerThread = ${e[1]};
const colPerThread = ${e[0]};
const innerElementSize = ${y};
const tileInner = ${i};

@compute @workgroup_size(${t[0]}, ${t[1]}, ${t[2]})
fn main(@builtin(local_invocation_id) localId : vec3<u32>,
        @builtin(global_invocation_id) globalId : vec3<u32>,
        @builtin(workgroup_id) workgroupId : vec3<u32>) {
  let localRow = i32(localId.y);
  let tileRow = localRow * rowPerThread;
  let tileCol = i32(localId.x);

  let globalRow =i32(globalId.y) * rowPerThread;
  let globalCol = i32(globalId.x);
  let batch = ${s?"0":"i32(globalId.z)"};
  ${a?`let batchIndices = ${a.offsetToIndices("u32(batch)")};`:""}
  let globalRowStart = i32(workgroupId.y) * ${d};

  let num_tiles = ${s?`${Math.ceil(u/i)}`:"(uniforms.dim_inner - 1) / tileInner + 1"};
  var kStart = ${s?`i32(globalId.z) * ${u}`:"0"};

  var acc: array<vec4<${r}>, rowPerThread>;

  // Loop over shared dimension.
  let tileRowB = localRow * ${b};
  for (var t = 0; t < num_tiles; t = t + 1) {
      // Load one tile of A into local memory.
      for (var innerRow = 0; innerRow < rowPerThread; innerRow = innerRow + 1) {
          let inputRow = tileRow + innerRow;
          let inputCol = tileCol;
          ${_d(n,a)}
      }

      // Load one tile of B into local memory.
      for (var innerRow = 0; innerRow < ${b}; innerRow = innerRow + 1) {
          let inputRow = tileRowB + innerRow;
          let inputCol = tileCol;
          mm_Bsub[inputRow][inputCol] = mm_readB(batch, kStart + inputRow, globalCol${a?", batchIndices":""});
      }
      kStart = kStart + tileInner;
      workgroupBarrier();

      // Compute acc values for a single thread.
      for (var k = 0; k < tileInner / innerElementSize; k = k + 1) {
          let BCached0 = mm_Bsub[k * innerElementSize][tileCol];
          let BCached1 = mm_Bsub[k * innerElementSize + 1][tileCol];
          let BCached2 = mm_Bsub[k * innerElementSize + 2][tileCol];
          ${y===3?"":"let BCached3 = mm_Bsub[k * innerElementSize + 3][tileCol];"}

          ${yd(n,y)}
      }

      workgroupBarrier();
  }

  for (var innerRow = 0; innerRow < rowPerThread; innerRow = innerRow + 1) {
      mm_write(batch, globalRow + innerRow, globalCol, acc[innerRow]);
  }
}`},Vi=(e,t)=>e?`
            mm_Asub[inputRow][inputCol] = mm_readA(batch,
              kStart + inputRow,
              globalRowStart + inputCol${t?", batchIndices":""});
            `:`
            mm_Asub[inputRow][inputCol] = mm_readA(batch,
              globalRowStart + inputRow,
              kStart + inputCol${t?", batchIndices":""});
            `,wd=e=>e?"let ACached = mm_Asub[k][tileRow + innerRow];":"let ACached = mm_Asub[tileRow + innerRow][k];",Os=(e,t,r="f32",a,n=!1,i=32,s=!1,u=32,d=!1)=>{let c=e[1]*t[1],m=e[0]*t[0],g=n?c:i,y=n?i:c;if(!(y%t[1]===0&&g%t[0]===0&&i%t[1]===0))throw new Error(`tileAHight ${y} must be divisible by workgroupSize[1]${t[1]}, tileAWidth ${g} must be divisible by workgroupSize[0]${t[0]}, tileInner ${i} must be divisible by workgroupSize[1]${t[1]}`);let b=y/t[1],v=g/t[0],I=i/t[1],z=d?`
    let localRow = i32(localId.y);
    let localCol = i32(localId.x);
    let globalRowStart = i32(workgroupId.y) * ${c};
    let globalColStart = i32(workgroupId.x) * ${m};

    // Loop over shared dimension.
    for (var t = 0; t < num_tiles; t = t + 1) {
      // Load one tile of A into local memory.
      for (var inputRow = localRow; inputRow < ${y}; inputRow = inputRow + ${t[1]}) {
        for (var inputCol = localCol; inputCol < ${g}; inputCol = inputCol + ${t[0]}) {
          ${Vi(n,a)}
        }
      }
      // Load one tile of B into local memory.
      for (var inputRow = localRow; inputRow < ${i}; inputRow = inputRow + ${t[1]}) {
            for (var inputCol = localCol; inputCol < ${m}; inputCol = inputCol + ${t[0]}) {
          mm_Bsub[inputRow][inputCol] = mm_readB(batch,
            kStart + inputRow,
            globalColStart + inputCol${a?", batchIndices":""});
        }
      }
      kStart = kStart + tileInner;
      workgroupBarrier();

      // Compute acc values for a single thread.
      var BCached : array<${r}, colPerThread>;
      for (var k = 0; k < tileInner; k = k + 1) {
        for (var inner = 0; inner < colPerThread; inner = inner + 1) {
          BCached[inner] = mm_Bsub[k][localCol + inner * ${t[0]}];
        }
        for (var innerRow = 0; innerRow < rowPerThread; innerRow = innerRow + 1) {
          let ACached = ${n?`mm_Asub[k][localRow + innerRow * ${t[1]}];`:`mm_Asub[localRow + innerRow * ${t[1]}][k];`}
          for (var innerCol = 0; innerCol < colPerThread; innerCol = innerCol + 1) {
            acc[innerRow][innerCol] = acc[innerRow][innerCol] +
                ACached * BCached[innerCol];
          }
        }
      }
      workgroupBarrier();
    }
    for (var innerRow = 0; innerRow < rowPerThread; innerRow = innerRow + 1) {
      let gRow = globalRowStart + localRow + innerRow * ${t[1]};
      for (var innerCol = 0; innerCol < colPerThread; innerCol = innerCol + 1) {
        let gCol = globalColStart + localCol + innerCol * ${t[0]};
        mm_write(batch, gRow, gCol, acc[innerRow][innerCol]);
      }
    }
    `:`
let tileRow = i32(localId.y) * rowPerThread;
let tileCol = i32(localId.x) * colPerThread;

let globalRow = i32(globalId.y) * rowPerThread;
let globalCol = i32(globalId.x) * colPerThread;
let globalRowStart = i32(workgroupId.y) * ${c};

let tileRowA = i32(localId.y) * ${b};
let tileColA = i32(localId.x) * ${v};
let tileRowB = i32(localId.y) * ${I};
// Loop over shared dimension.
for (var t = 0; t < num_tiles; t = t + 1) {
  // Load one tile of A into local memory.
  for (var innerRow = 0; innerRow < ${b}; innerRow = innerRow + 1) {
    for (var innerCol = 0; innerCol < ${v}; innerCol = innerCol + 1) {
      let inputRow = tileRowA + innerRow;
      let inputCol = tileColA + innerCol;
      ${Vi(n,a)}
    }
  }

  // Load one tile of B into local memory.
  for (var innerRow = 0; innerRow < ${I}; innerRow = innerRow + 1) {
    for (var innerCol = 0; innerCol < colPerThread; innerCol = innerCol + 1) {
      let inputRow = tileRowB + innerRow;
      let inputCol = tileCol + innerCol;
      mm_Bsub[inputRow][inputCol] = mm_readB(batch,
        kStart + inputRow,
        globalCol + innerCol${a?", batchIndices":""});
    }
  }
  kStart = kStart + tileInner;
  workgroupBarrier();

  // Compute acc values for a single thread.
  var BCached : array<${r}, colPerThread>;
  for (var k = 0; k < tileInner; k = k + 1) {
    for (var inner = 0; inner < colPerThread; inner = inner + 1) {
      BCached[inner] = mm_Bsub[k][tileCol + inner];
    }

    for (var innerRow = 0; innerRow < rowPerThread; innerRow = innerRow + 1) {
      ${wd(n)}
      for (var innerCol = 0; innerCol < colPerThread; innerCol = innerCol + 1) {
        acc[innerRow][innerCol] = acc[innerRow][innerCol] + ACached * BCached[innerCol];
      }
    }
  }

  workgroupBarrier();
}

for (var innerRow = 0; innerRow < rowPerThread; innerRow = innerRow + 1) {
  for (var innerCol = 0; innerCol < colPerThread; innerCol = innerCol + 1) {
    mm_write(batch, globalRow + innerRow, globalCol + innerCol,
        acc[innerRow][innerCol]);
  }
}
`;return`
  var<workgroup> mm_Asub : array<array<${r}, ${g}>, ${y}>;
  var<workgroup> mm_Bsub : array<array<${r}, ${m}>, ${i}>;
  const rowPerThread = ${e[1]};
  const colPerThread = ${e[0]};
  const tileInner = ${i};

@compute @workgroup_size(${t[0]}, ${t[1]}, ${t[2]})
fn main(@builtin(local_invocation_id) localId : vec3<u32>,
        @builtin(global_invocation_id) globalId : vec3<u32>,
        @builtin(workgroup_id) workgroupId : vec3<u32>) {
    let batch = ${s?"0":"i32(globalId.z)"};
    ${a?`let batchIndices = ${a.offsetToIndices("u32(batch)")};`:""}
    let num_tiles = ${s?`${Math.ceil(u/i)}`:"(uniforms.dim_inner - 1) / tileInner + 1"};
    var kStart = ${s?`i32(globalId.z) * ${u}`:"0"};

    var acc : array<array<${r}, colPerThread>, rowPerThread>;
    ${z}
  }
`},vd=(e,t,r,a,n=!1)=>{let[i,s,u,d]=a,c=st(a[0].type.tensor);return`
    fn mm_readA(batch: i32, row: i32, colIn: i32, batchIndices: ${i.type.indices}) -> ${ut(e,c)} {
      var value = ${ut(e,c)}(0.0);
      let col = colIn * ${e};
      if(row < uniforms.dim_a_outer && col < uniforms.dim_inner)
      {
        var aIndices: ${s.type.indices};
        ${Ma("aIndices",s,s.rank-2,i.rank,"batchIndices")}
        ${s.indicesSet("aIndices",s.rank-2,"u32(row)")}
        ${s.indicesSet("aIndices",s.rank-1,"u32(colIn)")}
        value = ${s.getByIndices("aIndices")};
      }
      return value;
    }

    fn mm_readB(batch: i32, row: i32, colIn: i32, batchIndices: ${i.type.indices}) -> ${ut(e,c)} {
      var value = ${ut(e,c)}(0.0);
      let col = colIn * ${e};
      if(row < uniforms.dim_inner && col < uniforms.dim_b_outer)
      {
        var bIndices: ${u.type.indices};
        ${Ma("bIndices",u,u.rank-2,i.rank,"batchIndices")}
        ${u.indicesSet("bIndices",u.rank-2,"u32(row)")}
        ${u.indicesSet("bIndices",u.rank-1,"u32(colIn)")}
        value = ${u.getByIndices("bIndices")};
      }
      return value;
    }

    fn mm_write(batch: i32, row: i32, colIn: i32, valueIn: ${ut(e,c)}) {
      let col = colIn * ${e};
      if (row < uniforms.dim_a_outer && col < uniforms.dim_b_outer) {
        var value = valueIn;
        let coords = vec3<i32>(batch, row, colIn);
        ${t?`value = value + ${n?"bias[colIn]":`${ut(e,c)}(bias[row])`};`:""}
        ${r}
        ${d.setByIndices("vec3<u32>(coords)","value")}
      }
    }
    `},Mn=(e,t,r,a,n=!1,i)=>{let s=e[0].dims,u=e[1].dims,d=s.slice(0,-2),c=u.slice(0,-2),m=a?a.slice(0,-2):r.slice(0,-2),g=q.size(m),y=s[s.length-2],b=s[s.length-1],v=u[u.length-1],I=b%4===0&&v%4===0,z=y<=8?[4,1,1]:[4,4,1],S=[8,8,1],k=[Math.ceil(v/S[0]/z[0]),Math.ceil(y/S[1]/z[1]),Math.ceil(g/S[2]/z[2])],R=I?4:1,C=[...d,y,b/R],D=C.length,M=[...c,b,v/R],N=M.length,T=[g,y,v/R],K=[{type:6,data:y},{type:6,data:v},{type:6,data:b}];Nr(t,K),K.push(...ce(m,C,M));let X=["rank","rank"],oe=e.length>2;oe&&(K.push(...ce(e[2].dims)),X.push("rank")),K.push(...ce(T));let ne=H=>{let ee=m.length,L=ro("batchDims",e[0].dataType,ee,1),Q=st(e[0].dataType),Y=G("a",e[0].dataType,D,R),Te=G("b",e[1].dataType,N,R),me=ue("result",e[0].dataType,T.length,R),_e=[Y,Te];if(oe){let Ge=n?R:1;_e.push(G("bias",e[2].dataType,e[2].dims.length,Ge))}let j=[{name:"dim_a_outer",type:"i32"},{name:"dim_b_outer",type:"i32"},{name:"dim_inner",type:"i32"}];Pr(t,j);let ie=st(me.type.tensor),re=Mr(t,me.type.value,ie),se=vd(R,oe,re,[L,Y,Te,me],n);return`
  ${H.registerUniforms(j).registerInternalVariables(L).declareVariables(..._e,me)}
  ${se}
  ${I?Rs(z,S,Q,L):Os(z,S,Q,L)}
                   `};return{name:"MatMul",shaderCache:{hint:`${z};${t.activation};${I};${n}`,inputDependencies:X},getRunData:()=>({outputs:[{dims:i?i(r):r,dataType:e[0].dataType}],dispatchGroup:{x:k[0],y:k[1],z:k[2]},programUniforms:K}),getShaderSource:ne}}}),D_=Z(()=>{"use strict";ge(),rr(),be(),Lr(),oo(),O_(),po(),bd=(e,t,r,a,n=!1,i,s=4,u=4,d=4,c="f32")=>{let m=K=>{switch(K){case 1:return"resData = x[xIndex];";case 3:return`resData = vec3<${c}>(x[xIndex], x[xIndex + 1], x[xIndex + 2]);`;case 4:return"resData = x[xIndex / 4];";default:throw new Error(`innerElementSize ${K} is not supported.`)}},g=K=>{switch(K){case 1:return"return w[row * i32(uniforms.w_shape[3]) + colIn];";case 4:return"return w[row * i32(uniforms.w_shape[3]) / 4 + colIn];";default:throw new Error(`innerElementSize ${K} is not supported.`)}},y=e?`
    let coord = vec4<i32>(batch, xRow, xCol, xCh);
    `:`
    let coord = vec4<i32>(batch, xCh, xRow, xCol);
    `,b=e?`
    let coords = vec4<i32>(
      batch,
      row / outWidth,
      row % outWidth,
      col);
    `:`
    let coords = vec4<i32>(
      batch,
      row,
      col / outWidth,
      col % outWidth);
    `,v=e?"i32(uniforms.x_shape[1])":"i32(uniforms.x_shape[2])",I=e?"i32(uniforms.x_shape[2])":"i32(uniforms.x_shape[3])",z=e?"row":"col",S=e?"col":"row",k=`
    let inChannels = i32(uniforms.w_shape[2]);
    let outWidth = ${e?"i32(uniforms.result_shape[2])":"i32(uniforms.result_shape[3])"};
    let outRow = ${z} / outWidth;
    let outCol = ${z} % outWidth;

    let WRow = ${S} / (i32(uniforms.w_shape[1]) * inChannels);
    let WCol = ${S} / inChannels % i32(uniforms.w_shape[1]);
    let xRow = outRow * uniforms.stride[0] + uniforms.dilation[0] * WRow - uniforms.pad[0];
    let xCol = outCol * uniforms.stride[1] + uniforms.dilation[1] * WCol - uniforms.pad[1];
    let xCh = ${S} % inChannels;
    var resData = ${ut(s,c)}(0.0);
    // The bounds checking is always needed since we use it to pad zero for
    // the 'same' padding type.
    if (xRow >= 0 && xRow < ${v} && xCol >= 0 && xCol < ${I}) {
      ${y}
      let xIndex = getIndexFromCoords4D(coord, vec4<i32>(uniforms.x_shape));
      ${m(s)}
    }
    return resData;`,R=e?t&&a?`
    let col = colIn * ${s};
    ${k}`:`
    let col = colIn * ${s};
    if (row < uniforms.dim_a_outer && col < uniforms.dim_inner) {
      ${k}
    }
    return ${ut(s,c)}(0.0);`:a&&r?`
    let col = colIn * ${s};
    ${k}`:`
    let col = colIn * ${s};
    if (row < uniforms.dim_inner && col < uniforms.dim_b_outer) {
      ${k}
    }
    return ${ut(s,c)}(0.0);`,C=e?a&&r?g(u):`
    let col = colIn * ${u};
    if (row < uniforms.dim_inner && col < uniforms.dim_b_outer) {
      ${g(u)}
    }
    return ${ut(u,c)}(0.0);`:`
    let col = colIn * ${u};
    if (row < uniforms.dim_inner && col < uniforms.dim_a_outer) {
      ${g(u)}
    }
    return ${ut(u,c)}(0.0);`,D=ut(d,c),M=ut(e?s:u,c),N=ut(e?u:s,c),T=Mr(i,D,c);return`
    fn mm_readA(batch: i32, row : i32, colIn : i32) -> ${M} {
      ${e?R:C}
    }

    fn mm_readB(batch: i32, row : i32, colIn : i32) -> ${N} {
      ${e?C:R}
    }

    fn mm_write(batch: i32, row : i32, colIn : i32, valueIn : ${D}) {
      let col = colIn * ${d};
      if (row < uniforms.dim_a_outer && col < uniforms.dim_b_outer)
      {
      var value = valueIn;
      let outWidth = ${e?"i32(uniforms.result_shape[2])":"i32(uniforms.result_shape[3])"};
      ${b}
      ${Fm(n)}
      ${T}
      setOutputAtCoords(coords[0], coords[1], coords[2], coords[3], value);
      }
    }`},Wm=(e,t,r,a,n,i,s,u,d)=>{let c=t.format==="NHWC",m=c?e[0].dims[3]:e[0].dims[1],g=r[0],y=c?r[2]:r[3],b=c?r[1]:r[2],v=c?r[3]:r[1],I=c&&(m%4===0||m%3===0)&&v%4===0,z=c?v:y*b,S=c?y*b:v,k=[8,8,1],R=a<=8?[4,1,1]:[4,4,1],C=[Math.ceil(z/k[0]/R[0]),Math.ceil(S/k[1]/R[1]),Math.ceil(g/k[2]/R[2])];De("verbose",()=>`[conv2d_mm_webgpu] dispatch = ${C}`);let D=I?c&&m%4!==0?3:4:1,M=k[1]*R[1],N=k[0]*R[0],T=Math.max(k[0]*D,k[1]),K=a%M===0,X=n%N===0,oe=i%T===0,ne=I?[D,4,4]:[1,1,1],H=[{type:6,data:a},{type:6,data:n},{type:6,data:i},{type:6,data:[t.pads[0],t.pads[1]]},{type:6,data:t.strides},{type:6,data:t.dilations}];Nr(t,H),H.push(...ce(e[0].dims,e[1].dims));let ee=["rank","rank"];s&&(H.push(...ce(e[2].dims)),ee.push("rank")),H.push(...ce(r));let L=Q=>{let Y=[{name:"dim_a_outer",type:"i32"},{name:"dim_b_outer",type:"i32"},{name:"dim_inner",type:"i32"},{name:"pad",type:"i32",length:2},{name:"stride",type:"i32",length:2},{name:"dilation",type:"i32",length:2}];Pr(t,Y);let Te=I?4:1,me=st(e[0].dataType),_e=`
      fn setOutputAtIndex(flatIndex : i32, value : ${I?`vec4<${me}>`:me}) {
        result[flatIndex] = ${I?`vec4<${me}>`:me}(value);
      }
      fn setOutputAtCoords(d0 : i32, d1 : i32, d2 : i32, d3 : i32, value : ${I?`vec4<${me}>`:me}) {
        let flatIndex = getOutputIndexFromCoords(vec4<i32>(d0, d1, d2, d3));
        setOutputAtIndex(flatIndex ${I?"/ 4":""}, value);
      }`,j=G("x",e[0].dataType,e[0].dims.length,D===3?1:D),ie=G("w",e[1].dataType,e[1].dims.length,Te),re=[j,ie],se=ue("result",e[0].dataType,r.length,Te);if(s){let Ge=G("bias",e[2].dataType,e[2].dims.length,Te);re.push(Ge),_e+=`
        fn getBiasByOutputCoords(coords : vec4<i32>) -> ${I?`vec4<${me}>`:me} {
          return bias[coords.${c?"w":"y"}${I?"/ 4":""}];
        }`}return`
        ${qm("uniforms.result_strides")}
        //struct Uniforms { xShape : vec4<i32>, wShape : vec4<i32>, outShape : vec4<i32>,
        //  outShapeStrides: vec3<i32>, filterDims : vec2<i32>, pad : vec2<i32>, stride : vec2<i32>,
        //  dilation : vec2<i32>, dimAOuter : i32, dimBOuter : i32, dimInner : i32 };
        ${Q.registerUniforms(Y).declareVariables(...re,se)}
        ${_e}
        ${bd(c,K,X,oe,s,t,ne[0],ne[1],ne[2],me)}
        ${I?Rs(R,k,me,void 0,!c,T):Os(R,k,me,void 0,!c,T,!1,void 0,u)}`};return{name:"Conv2DMatMul",shaderCache:{hint:`${t.cacheKey};${D};${I};${K};${X};${oe};${M};${N};${T}`,inputDependencies:ee},getRunData:()=>({outputs:[{dims:d?d(r):r,dataType:e[0].dataType}],dispatchGroup:{x:C[0],y:C[1],z:C[2]},programUniforms:H}),getShaderSource:L}}}),B_=Z(()=>{"use strict";ge(),rr(),ve(),be(),Lr(),oo(),$d=e=>{let t=1;for(let r=0;r<e.length;r++)t*=e[r];return t},Hi=e=>typeof e=="number"?[e,e,e]:e,Sa=(e,t)=>t<=1?e:e+(e-1)*(t-1),xd=(e,t,r,a=1)=>{let n=Sa(t,a);return Math.floor((e[0]*(r-1)-r+n)/2)},ji=(e,t,r,a,n)=>{n==null&&(n=xd(e,t[0],a[0]));let i=[0,0,0,r];for(let s=0;s<3;s++)e[s]+2*n>=t[s]&&(i[s]=Math.trunc((e[s]-t[s]+2*n)/a[s]+1));return i},kd=(e,t,r,a,n,i,s,u,d,c)=>{let m,g,y,b;if(e==="VALID"&&(e=0),typeof e=="number"){m={top:e,bottom:e,left:e,right:e,front:e,back:e};let v=ji([t,r,a,1],[u,d,c],1,[n,i,s],e);g=v[0],y=v[1],b=v[2]}else if(Array.isArray(e)){if(!e.every((I,z,S)=>I===S[0]))throw Error(`Unsupported padding parameter: ${e}`);m={top:e[0],bottom:e[1],left:e[2],right:e[3],front:e[4],back:e[5]};let v=ji([t,r,a,1],[u,d,c],1,[n,i,s],e[0]);g=v[0],y=v[1],b=v[2]}else if(e==="SAME_UPPER"){g=Math.ceil(t/n),y=Math.ceil(r/i),b=Math.ceil(a/s);let v=(g-1)*n+u-t,I=(y-1)*i+d-r,z=(b-1)*s+c-a,S=Math.floor(v/2),k=v-S,R=Math.floor(I/2),C=I-R,D=Math.floor(z/2),M=z-D;m={top:R,bottom:C,left:D,right:M,front:S,back:k}}else throw Error(`Unknown padding parameter: ${e}`);return{padInfo:m,outDepth:g,outHeight:y,outWidth:b}},Gm=(e,t,r,a,n,i=!1,s="channelsLast")=>{let u,d,c,m,g;if(s==="channelsLast")[u,d,c,m,g]=e;else if(s==="channelsFirst")[u,g,d,c,m]=e;else throw new Error(`Unknown dataFormat ${s}`);let[y,,b,v,I]=t,[z,S,k]=Hi(r),[R,C,D]=Hi(a),M=Sa(b,R),N=Sa(v,C),T=Sa(I,D),{padInfo:K,outDepth:X,outHeight:oe,outWidth:ne}=kd(n,d,c,m,z,S,k,M,N,T),H=i?y*g:y,ee=[0,0,0,0,0];return s==="channelsFirst"?ee=[u,H,X,oe,ne]:s==="channelsLast"&&(ee=[u,X,oe,ne,H]),{batchSize:u,dataFormat:s,inDepth:d,inHeight:c,inWidth:m,inChannels:g,outDepth:X,outHeight:oe,outWidth:ne,outChannels:H,padInfo:K,strideDepth:z,strideHeight:S,strideWidth:k,filterDepth:b,filterHeight:v,filterWidth:I,effectiveFilterDepth:M,effectiveFilterHeight:N,effectiveFilterWidth:T,dilationDepth:R,dilationHeight:C,dilationWidth:D,inShape:e,outShape:ee,filterShape:t}},Vm=(e,t,r,a,n,i)=>{let s=i==="channelsLast",u=s?e[0].dims[3]:e[0].dims[1],d=!1,c=[64,1,1],m={x:r.map((k,R)=>R)},g=[Math.ceil($d(m.x.map(k=>r[k]))/c[0]),1,1];De("verbose",()=>`[conv3d_naive_webgpu] dispatch = ${g}`);let y=d?s&&u%4!==0?3:4:1,b=q.size(r),v=[{type:12,data:b},{type:12,data:a},{type:12,data:n},{type:12,data:t.strides},{type:12,data:t.dilations}];Nr(t,v),v.push(...ce(e[0].dims,e[1].dims));let I=["rank","rank"],z=e.length===3;z&&(v.push(...ce(e[2].dims)),I.push("rank")),v.push(...ce(r));let S=k=>{let R=[{name:"output_size",type:"u32"},{name:"filter_dims",type:"u32",length:a.length},{name:"pads",type:"u32",length:n.length},{name:"strides",type:"u32",length:t.strides.length},{name:"dilations",type:"u32",length:t.dilations.length}];Pr(t,R);let C=d?4:1,D=st(e[0].dataType),M=G("x",e[0].dataType,e[0].dims.length,y===3?1:y),N=G("W",e[1].dataType,e[1].dims.length,C),T=[M,N],K=ue("result",e[0].dataType,r.length,C),X="";if(z){let H=G("bias",e[2].dataType,e[2].dims.length,C);T.push(H),X+=`
        fn getBiasByOutputCoords(coords : array<u32, 5>) -> ${d?`vec4<${D}>`:D} {
          return bias[${s?de("coords",4,5):de("coords",1,5)}${d?"/ 4":""}];
        }`}let oe=ut(y,D),ne=Mr(t,oe,D);return`
            ${X}
            fn getX(d0 : u32, d1 : u32, d2 : u32, d3 : u32, d4 : u32) -> ${D} {
              let aIndices = array<u32, 5>(d0, d1, d2, d3, d4);
              return ${M.getByIndices("aIndices")};
            }
            fn getW(d0 : u32, d1 : u32, d2 : u32, d3 : u32, d4 : u32) -> ${D} {
              let aIndices = array<u32, 5>(d0, d1, d2, d3, d4);
              return ${N.getByIndices("aIndices")};
            }
          ${k.registerUniforms(R).declareVariables(...T,K)}
          ${k.mainStart()}
          ${k.guardAgainstOutOfBoundsWorkgroupSizes("uniforms.output_size")}
              let coords = ${K.offsetToIndices("global_idx")};
              let batch = ${de("coords",0,M.rank)};
              let d2 = ${s?de("coords",M.rank-1,M.rank):de("coords",1,M.rank)};
              let xFRCCorner = vec3<u32>(${s?de("coords",1,M.rank):de("coords",2,M.rank)},
              ${s?de("coords",2,M.rank):de("coords",3,M.rank)},
              ${s?de("coords",3,M.rank):de("coords",4,M.rank)}) * uniforms.strides - uniforms.pads;
              let xFCorner = xFRCCorner.x;
              let xRCorner = xFRCCorner.y;
              let xCCorner = xFRCCorner.z;
              let xShapeY = ${s?de("uniforms.x_shape",1,M.rank):de("uniforms.x_shape",2,M.rank)};
              let xShapeZ = ${s?de("uniforms.x_shape",2,M.rank):de("uniforms.x_shape",3,M.rank)};
              let xShapeW = ${s?de("uniforms.x_shape",3,M.rank):de("uniforms.x_shape",4,M.rank)};
              let xShapeU = ${s?de("uniforms.x_shape",4,M.rank):de("uniforms.x_shape",1,M.rank)};
              let inputDepthNearestVec4 = (xShapeU / 4) * 4;
              let inputDepthVec4Remainder = xShapeU % 4;

              var value = ${D}(0);
              for (var wF = 0u; wF < uniforms.filter_dims[0]; wF++) {
                let xF = xFCorner + wF * uniforms.dilations[0];
                if (xF < 0 || xF >= xShapeY) {
                  continue;
                }

                for (var wR = 0u; wR < uniforms.filter_dims[1]; wR++) {
                  let xR = xRCorner + wR * uniforms.dilations[1];
                  if (xR < 0 || xR >= xShapeZ) {
                    continue;
                  }

                  for (var wC = 0u; wC < uniforms.filter_dims[2]; wC++) {
                    let xC = xCCorner + wC * uniforms.dilations[2];
                    if (xC < 0 || xC >= xShapeW) {
                      continue;
                    }

                    for (var d1 = 0u; d1 < inputDepthNearestVec4; d1 += 4) {
                      ${s?`let xValues = vec4<${D}>(
                               getX(batch, xF, xR, xC, d1),
                               getX(batch, xF, xR, xC, d1 + 1),
                               getX(batch, xF, xR, xC, d1 + 2),
                               getX(batch, xF, xR, xC, d1 + 3));
                            `:`let xValues = vec4<${D}>(
                               getX(batch, d1, xF, xR, xC),
                               getX(batch, d1 + 1, xF, xR, xC),
                               getX(batch, d1 + 2, xF, xR, xC),
                               getX(batch, d1 + 3, xF, xR, xC));
                            `}
                            let wValues = vec4<${D}>(
                              getW(d2, d1, wF, wR, wC),
                              getW(d2, d1 + 1, wF, wR, wC),
                              getW(d2, d1 + 2, wF, wR, wC),
                              getW(d2, d1 + 3, wF, wR, wC));
                      value += dot(xValues, wValues);
                    }
                    if (inputDepthVec4Remainder == 1) {
                        ${s?`value += getX(batch, xF, xR, xC, inputDepthNearestVec4)
                          * getW(d2, inputDepthNearestVec4, wF, wR, wC);`:`value += getX(batch, inputDepthNearestVec4, xF, xR, xC)
                          * getW(d2, inputDepthNearestVec4, wF, wR, wC);`}
                    } else if (inputDepthVec4Remainder == 2) {
                      ${s?`let xValues = vec2<${D}>(
                        getX(batch, xF, xR, xC, inputDepthNearestVec4),
                        getX(batch, xF, xR, xC, inputDepthNearestVec4 + 1));
                      `:`let xValues = vec2<${D}>(
                        getX(batch, inputDepthNearestVec4, xF, xR, xC),
                        getX(batch, inputDepthNearestVec4 + 1, xF, xR, xC));
                    `}
                    let wValues = vec2<${D}>(
                      getW(d2, inputDepthNearestVec4, wF, wR, wC),
                      getW(d2, inputDepthNearestVec4 + 1, wF, wR, wC));
                      value += dot(xValues, wValues);
                    } else if (inputDepthVec4Remainder == 3) {
                      ${s?`let xValues = vec3<${D}>(
                        getX(batch, xF, xR, xC, inputDepthNearestVec4),
                        getX(batch, xF, xR, xC, inputDepthNearestVec4 + 1),
                        getX(batch, xF, xR, xC, inputDepthNearestVec4 + 2));
                      `:`let xValues = vec3<${D}>(
                        getX(batch, inputDepthNearestVec4, xF, xR, xC),
                        getX(batch, inputDepthNearestVec4 + 1, xF, xR, xC),
                        getX(batch, inputDepthNearestVec4 + 2, xF, xR, xC));
                    `}
                    let wValues = vec3<${D}>(
                      getW(d2, inputDepthNearestVec4, wF, wR, wC),
                      getW(d2, inputDepthNearestVec4 + 1, wF, wR, wC),
                      getW(d2, inputDepthNearestVec4 + 2, wF, wR, wC));
                      value += dot(xValues, wValues);
                    }
                  }
                }
              }
              ${z?"value = value + getBiasByOutputCoords(coords)":""};
              ${ne}
              result[global_idx] = ${D}(value);
          }`};return{name:"Conv3DNaive",shaderCache:{hint:`${t.cacheKey};${s};${y};${z}`,inputDependencies:I},getRunData:()=>({outputs:[{dims:r,dataType:e[0].dataType}],dispatchGroup:{x:g[0],y:g[1],z:g[2]},programUniforms:v}),getShaderSource:S}}}),M_=Z(()=>{"use strict";ge(),ve(),be(),Lr(),Hm=(e,t,r,a)=>{let n=e.length>2,i=n?"value += b[output_channel];":"",s=e[0].dims,u=e[1].dims,d=t.format==="NHWC",c=d?r[3]:r[1],m=c/t.group,g=d&&m>=4?et(c):1,y=q.size(r)/g,b=[{type:12,data:y},{type:12,data:t.dilations},{type:12,data:[t.strides[0],t.strides[1]]},{type:12,data:[t.pads[0],t.pads[1]]},{type:12,data:m}];Nr(t,b),b.push(...ce(s,[u[0],u[1],u[2],u[3]/g]));let v=n?["rank","rank","rank"]:["rank","rank"];b.push(...ce([r[0],r[1],r[2],r[3]/g]));let I=z=>{let S=ue("output",e[0].dataType,r.length,g),k=st(S.type.tensor),R=Mr(t,S.type.value,k),C=G("x",e[0].dataType,s.length),D=G("w",e[1].dataType,u.length,g),M=[C,D];n&&M.push(G("b",e[2].dataType,e[2].dims,g));let N=[{name:"output_size",type:"u32"},{name:"dilations",type:"u32",length:t.dilations.length},{name:"strides",type:"u32",length:2},{name:"pads",type:"u32",length:2},{name:"output_channels_per_group",type:"u32"}];Pr(t,N);let T=d?`
      for (var wHeight: u32 = 0u; wHeight < uniforms.w_shape[0]; wHeight++) {
        let xHeight = xRCCorner.x + wHeight * uniforms.dilations[0];

        if (xHeight < 0u || xHeight >= uniforms.x_shape[1]) {
          continue;
        }

        for (var wWidth: u32 = 0u; wWidth < uniforms.w_shape[1]; wWidth++) {
          let xWidth = xRCCorner.y + wWidth * uniforms.dilations[1];
          if (xWidth < 0u || xWidth >= uniforms.x_shape[2]) {
            continue;
          }

          for (var wInChannel: u32 = 0u; wInChannel < uniforms.w_shape[2]; wInChannel++) {
            let input_channel = in_channel_offset + wInChannel;
            let xVal = ${C.get("batch","xHeight","xWidth","input_channel")};
            let wVal = ${D.get("wHeight","wWidth","wInChannel","output_channel")};
            value += xVal * wVal;
          }
        }
      }
      `:`
      for (var wInChannel: u32 = 0u; wInChannel < uniforms.w_shape[1]; wInChannel++) {
        let input_channel = in_channel_offset + wInChannel;
        for (var wHeight: u32 = 0u; wHeight < uniforms.w_shape[2]; wHeight++) {
          let xHeight = xRCCorner.x + wHeight * uniforms.dilations[0];

          if (xHeight < 0u || xHeight >= uniforms.x_shape[2]) {
            continue;
          }

          for (var wWidth: u32 = 0u; wWidth < uniforms.w_shape[3]; wWidth++) {
            let xWidth = xRCCorner.y + wWidth * uniforms.dilations[1];
            if (xWidth < 0u || xWidth >= uniforms.x_shape[3]) {
              continue;
            }

            let xVal = ${C.get("batch","input_channel","xHeight","xWidth")};
            let wVal = ${D.get("output_channel","wInChannel","wHeight","wWidth")};
            value += xVal * wVal;
          }
        }
      }
      `;return`
  ${z.registerUniforms(N).declareVariables(...M,S)}

  ${z.mainStart()}
    ${z.guardAgainstOutOfBoundsWorkgroupSizes("uniforms.output_size")}

    let outputIndices = ${S.offsetToIndices("global_idx")};
    let batch: u32 = outputIndices[0];
    let output_channel: u32 = outputIndices[${d?3:1}];
    let xRCCorner: vec2<u32> = vec2<u32>(outputIndices[${d?1:2}], outputIndices[${d?2:3}]) * uniforms.strides - uniforms.pads;
    let group_id: u32 = output_channel * ${g} / uniforms.output_channels_per_group;
    var in_channel_offset = group_id * uniforms.w_shape[${d?2:1}];

    var value: ${S.type.value} = ${S.type.value}(0);
    ${T}
    ${i}
    ${R}
    ${S.setByOffset("global_idx","value")}
  }`};return{name:"GroupedConv",shaderCache:{hint:`${t.cacheKey}_${g}`,inputDependencies:v},getRunData:()=>({outputs:[{dims:a?a(r):r,dataType:e[0].dataType}],dispatchGroup:{x:Math.ceil(y/64)},programUniforms:b}),getShaderSource:I}},jm=(e,t,r,a)=>{let n=e.length>2,i=et(r[3]),s=et(r[2]),u=q.size(r)/i/s,d=[e[0].dims[0],e[0].dims[1],e[0].dims[2],e[0].dims[3]/i],c=[e[1].dims[0],e[1].dims[1],e[1].dims[2],e[1].dims[3]/i],m=[r[0],r[1],r[2],r[3]/i],g=[{type:12,data:u},{type:6,data:[t.strides[0],t.strides[1]]},{type:6,data:[t.pads[0],t.pads[1]]}];Nr(t,g),g.push(...ce(d,c,m));let y=(s-1)*t.strides[1]+c[1],b=v=>{let I=ue("output",e[0].dataType,m.length,i),z=st(I.type.tensor),S=Mr(t,I.type.value,z),k=G("x",e[0].dataType,d.length,i),R=G("w",e[1].dataType,c.length,i),C=[k,R];n&&C.push(G("b",e[2].dataType,e[2].dims,i));let D=n?"value += b[output_channel];":"",M=[{name:"output_size",type:"u32"},{name:"strides",type:"i32",length:2},{name:"pads",type:"i32",length:2}];return Pr(t,M),`
  ${v.registerUniforms(M).declareVariables(...C,I)}
  ${v.mainStart()}
    ${v.guardAgainstOutOfBoundsWorkgroupSizes("uniforms.output_size")}
    let width0 = uniforms.output_shape[3];
    let output_channel = global_idx % width0;
    var index1 = global_idx / width0;
    let width1 = uniforms.output_shape[2] / ${s}u;
    let col = (index1 % width1) * ${s}u;
    index1 = index1 / width1;
    let row = index1 % uniforms.output_shape[1];
    let batch = index1 / uniforms.output_shape[1];

    let x_corner = vec2<i32>(i32(row), i32(col)) * uniforms.strides - uniforms.pads;

    var x_vals: array<${k.type.value}, ${y}>;
    var values: array<${I.type.value}, ${s}>;
    let input_channel = output_channel;
    // Use constant instead of uniform can give better performance for w's height/width.
    for (var w_height: u32 = 0u; w_height < ${c[0]}; w_height++) {
      let x_height = x_corner.x + i32(w_height);
      if (x_height >= 0 && u32(x_height) < uniforms.x_shape[1]) {
        for (var i = 0; i < ${y}; i++) {
          let x_width = x_corner.y + i;
          if (x_width >= 0 && u32(x_width) < uniforms.x_shape[2]) {
            x_vals[i] = ${k.get("batch","u32(x_height)","u32(x_width)","input_channel")};
          } else {
            x_vals[i] = ${k.type.value}(0);
          }
        }
        for (var w_width: u32 = 0u; w_width < ${c[1]}; w_width++) {
          let w_val = ${R.get("w_height","w_width","0","output_channel")};
          for (var i = 0u; i < ${s}u; i++) {
            values[i] = fma(x_vals[i * u32(uniforms.strides[1]) + w_width], w_val, values[i]);
          }
        }
      }
    }

    for (var i = 0u; i < ${s}u; i++) {
      var value = values[i];
      ${D}
      ${S}
      ${I.set("batch","row","col + i","output_channel","value")};
    }
  }`};return{name:"GroupedConv-Vectorize",shaderCache:{hint:`${t.cacheKey};${i};${s};${y};${c[0]};${c[1]}`,inputDependencies:n?["rank","rank","type"]:["rank","rank"]},getRunData:()=>({outputs:[{dims:a?a(r):r,dataType:e[0].dataType}],dispatchGroup:{x:Math.ceil(u/64)},programUniforms:g}),getShaderSource:b}}}),N_=Z(()=>{"use strict";ve(),D_(),B_(),po(),M_(),Lr(),lo(),gr(),Sd=(e,t,r,a,n,i)=>{let s=e[0],u=e.slice(i?1:2,i?3:4),d=u.length,c=t[0],m=t.slice(2).map((y,b)=>y+(y-1)*(r[b]-1)),g=u.map((y,b)=>y+a[b]+a[b+d]).map((y,b)=>Math.floor((y-m[b]+n[b])/n[b]));return g.splice(0,0,s),g.splice(i?3:1,0,c),g},xn=[2,3,1,0],Ed=(e,t)=>{if(!e||e.length!==2&&e.length!==3)throw new Error("Conv requires 2 or 3 inputs");if(e[0].dims.length>5)throw new Error("greater than 5D is not supported");if(e[0].dims.length!==e[1].dims.length)throw new Error("filter does not have same dimension as input");let r=e[0].dims[t.format==="NHWC"?e[0].dims.length-1:1],a=e[1].dims[1]*t.group;if(r!==a)throw new Error("FILTER_IN_CHANNEL should be equal to DATA_CHANNEL");if(e.length===3&&(e[2].dims.length!==1||e[1].dims[0]!==e[2].dims[0]))throw new Error("invalid bias");let n=e[0].dims.length-2;if(t.dilations.length!==n)throw new Error(`dilations should be ${n}D`);if(t.strides.length!==n)throw new Error(`strides should be ${n}D`);if(t.pads.length!==n*2)throw new Error(`pads should be ${n*2}D`);if(t.kernelShape.length!==0&&t.kernelShape.length!==e[1].dims.length-2)throw new Error("invalid kernel shape")},kn=(e,t)=>{let r=e.kernelShape.slice();r.length<t[1].dims.length-2&&r.push(...Array(t[1].dims.length-2-r.length).fill(0));for(let i=2;i<t[1].dims.length;++i)r[i-2]===0&&(r[i-2]=t[1].dims[i]);let a=e.pads.slice();Dn.adjustPadsBasedOnAutoPad(t[0].dims,e.strides,e.dilations,r,a,e.format==="NHWC",e.autoPad);let n=Object.assign({},e);return Object.assign(n,{kernelShape:r,pads:a}),n},Ds=e=>{let t=so(e),r=e.format,a=["NOTSET","VALID","SAME_UPPER","SAME_LOWER"][e.auto_pad],n=e.dilations,i=e.group,s=e.kernel_shape,u=e.pads,d=e.strides,c=e.w_is_const();return{autoPad:a,format:r,dilations:n,group:i,kernelShape:s,pads:u,strides:d,wIsConst:c,...t,cacheKey:`${e.format};${t.activation};`}},Ki=(e,t,r,a)=>{let n=r.format==="NHWC",i=Sd(t[0].dims,t[1].dims,r.dilations,r.pads,r.strides,n);if(r.group!==1){let M=[t[0]];if(n){let N=e.kernelCustomData.wT??e.compute(bt(t[1],xn),{inputs:[1],outputs:[r.wIsConst?-2:-1]})[0];r.wIsConst&&!e.kernelCustomData.wT&&(e.kernelCustomData.wT=N),M.push(N)}else M.push(t[1]);t.length===3&&M.push(t[2]),!e.adapterInfo.isArchitecture("ampere")&&n&&t[1].dims[0]===r.group&&t[1].dims[1]===1&&r.dilations[0]===1&&r.dilations[1]===1?e.compute(jm(M,r,i,a),{inputs:M}):e.compute(Hm(M,r,i,a),{inputs:M});return}let s=t.length===3,u=t[0].dims[n?1:2],d=t[0].dims[n?2:3],c=t[0].dims[n?3:1],m=t[1].dims[2],g=t[1].dims[3],y=i[n?1:2],b=i[n?2:3],v=i[n?3:1],I=n&&m===u&&g===d&&r.pads[0]===0&&r.pads[1]===0;if(I||m===1&&g===1&&r.dilations[0]===1&&r.dilations[1]===1&&r.strides[0]===1&&r.strides[1]===1&&r.pads[0]===0&&r.pads[1]===0){let M=i[0],N,T,K,X=[];if(n){let H=e.kernelCustomData.wT??e.compute(bt(t[1],xn),{inputs:[1],outputs:[r.wIsConst?-2:-1]})[0];if(r.wIsConst&&!e.kernelCustomData.wT&&(e.kernelCustomData.wT=H),I){let ee=u*d*c;N=t[0].reshape([1,M,ee]),T=H.reshape([1,ee,v]),K=[1,M,v]}else N=t[0].reshape([M,u*d,c]),T=H.reshape([1,c,v]),K=[M,y*b,v];X.push(N),X.push(T)}else N=t[0].reshape([M,c,u*d]),T=t[1].reshape([1,v,c]),K=[M,v,y*b],X.push(T),X.push(N);s&&X.push(t[2]);let oe=K[2],ne=X[0].dims[X[0].dims.length-1];oe<8&&ne<8?e.compute(uo(X,r,i,K,n,a),{inputs:X}):e.compute(Mn(X,r,i,K,n,a),{inputs:X});return}let z=!0,S=e.kernelCustomData.wT??e.compute(bt(t[1],xn),{inputs:[1],outputs:[r.wIsConst?-2:-1]})[0];r.wIsConst&&!e.kernelCustomData.wT&&(e.kernelCustomData.wT=S);let k=[t[0],S];s&&k.push(t[2]);let R=n?y*b:v,C=n?v:y*b,D=m*g*c;e.compute(Wm(k,r,i,R,C,D,s,z,a),{inputs:k})},Td=(e,t)=>{let r=t.format==="NHWC",a=[e.inputs[0].reshape(r?[e.inputs[0].dims[0],1,e.inputs[0].dims[1],e.inputs[0].dims[2]]:[e.inputs[0].dims[0],e.inputs[0].dims[1],1,e.inputs[0].dims[2]]),e.inputs[1].reshape([e.inputs[1].dims[0],e.inputs[1].dims[1],1,e.inputs[1].dims[2]])];e.inputs.length===3&&a.push(e.inputs[2]);let n=[0,t.pads[0],0,t.pads[1]],i=[1].concat(t.strides),s=[1].concat(t.dilations),u=[1].concat(t.kernelShape),d=kn({...t,pads:n,strides:i,dilations:s,kernelShape:u},a);Ki(e,a,d,c=>r?[c[0],c[2],c[3]]:[c[0],c[1],c[3]])},Id=(e,t,r)=>{let a=r.format==="NHWC"?"channelsLast":"channelsFirst",n=kn(r,t),i=r.autoPad==="NOTSET"?r.pads:r.autoPad,s=Gm(t[0].dims,t[1].dims,r.strides,r.dilations,i,!1,a);e.compute(Vm(t,n,s.outShape,[s.filterDepth,s.filterHeight,s.filterWidth],[s.padInfo.front,s.padInfo.top,s.padInfo.left],a))},Bs=(e,t)=>{if(Ed(e.inputs,t),e.inputs[0].dims.length===3)Td(e,t);else if(e.inputs[0].dims.length===5)Id(e,e.inputs,t);else{let r=kn(t,e.inputs);Ki(e,e.inputs,r)}}}),P_=Z(()=>{"use strict";ge(),rr(),ve(),be(),Km=(e,t,r)=>{let a=e.length>2,n=t.outputShape,i=t.format==="NHWC",s=t.group,u=e[1].dims,d=u[2]/s,c=u[3],m=i?et(d):1,g=i&&c===1&&d>=4,y=g?Math.floor(d/4)*4:Math.floor(d/m)*m,b=d-y,v=i?et(c):1,I=i?c===1?m:v:1,z=q.size(n)/v,S=[Math.ceil(z/64),1,1];De("verbose",()=>`[conv2d_backprop_webgpu] dispatch = ${S}`);let k=["rank","rank"],R=[t.strides[0],t.strides[1]],C=[t.kernelShape[i?1:2],t.kernelShape[i?2:3]],D=[t.dilations[0],t.dilations[1]],M=[C[0]+(t.dilations[0]<=1?0:(t.kernelShape[i?1:2]-1)*(t.dilations[0]-1)),C[1]+(t.dilations[1]<=1?0:(t.kernelShape[i?2:3]-1)*(t.dilations[1]-1))],N=[M[0]-1-Math.floor((t.pads[0]+t.pads[2])/2),M[1]-1-Math.floor((t.pads[1]+t.pads[3])/2)],T=[{type:12,data:z},{type:12,data:R},{type:12,data:C},{type:12,data:D},{type:12,data:M},{type:6,data:N},{type:12,data:y},{type:12,data:d},{type:12,data:c},...ce(e[0].dims,e[1].dims)];a&&(T.push(...ce(e[2].dims)),k.push("rank")),T.push(...ce(n));let K=X=>{let oe=[{name:"output_size",type:"u32"},{name:"strides",type:"u32",length:R.length},{name:"filter_dims",type:"u32",length:C.length},{name:"dilations",type:"u32",length:C.length},{name:"effective_filter_dims",type:"u32",length:M.length},{name:"pads",type:"i32",length:N.length},{name:"input_channels_per_group_int",type:"u32"},{name:"input_channels_per_group",type:"u32"},{name:"output_channels_per_group",type:"u32"}],ne=st(e[0].dataType),H=i?1:2,ee=i?2:3,L=i?3:1,Q=G("W",e[1].dataType,e[1].dims.length,I),Y=G("Dy",e[0].dataType,e[0].dims.length,m),Te=[Y,Q];a&&Te.push(G("bias",e[2].dataType,[n[L]].length,v));let me=ue("result",e[0].dataType,n.length,v),_e=()=>{let re="";if(g)m===4?re+=`
        let xValue = ${Y.getByOffset("x_offset")};
        let wValue = ${Q.getByOffset("w_offset")};
        dotProd = dotProd + dot(xValue, wValue);
        x_offset += 1u;
        w_offset += 1u;`:m===2?re+=`
          dotProd = dotProd + dot(vec4<${ne}>(${Y.getByOffset("x_offset")}, ${Y.getByOffset("x_offset + 1u")}), vec4<${ne}>(${Q.getByOffset("w_offset")}, ${Q.getByOffset("w_offset + 1u")}));
          x_offset += 2u;
          w_offset += 2u;`:m===1&&(re+=`
          dotProd = dotProd + dot(vec4<${ne}>(${Y.getByOffset("x_offset")}, ${Y.getByOffset("x_offset + 1u")}, ${Y.getByOffset("x_offset + 2u")}, ${Y.getByOffset("x_offset + 3u")}), vec4<${ne}>(${Q.getByOffset("w_offset")}, ${Q.getByOffset("w_offset + 1u")}, ${Q.getByOffset("w_offset + 2u")}, ${Q.getByOffset("w_offset + 3u")}));
          x_offset += 4u;
          w_offset += 4u;`);else if(re+=`
                  let xValue = ${i?Y.getByOffset(`${Y.indicesToOffset(`${Y.type.indices}(batch, idyR, idyC, inputChannel)`)} / ${m}`):Y.get("batch","inputChannel","idyR","idyC")};
        `,m===1)re+=`
          let w_offset = ${Q.indicesToOffset(`${Q.type.indices}(u32(wRPerm), u32(wCPerm), inputChannel, wOutChannel)`)};
          let wValue = ${Q.getByOffset(`w_offset / ${I}`)};
          dotProd = dotProd + xValue * wValue;`;else for(let se=0;se<m;se++)re+=`
            let wValue${se} = ${Q.getByOffset(`${Q.indicesToOffset(`${Q.type.indices}(u32(wRPerm), u32(wCPerm), inputChannel + ${se}, wOutChannel)`)} / ${I}`)};
            dotProd = dotProd + xValue[${se}] * wValue${se};`;return re},j=()=>{if(b===0)return"";if(!g)throw new Error(`packInputAs4 ${g} is not true.`);let re="";if(m===1){re+="dotProd = dotProd";for(let se=0;se<b;se++)re+=`
            + ${Y.getByOffset(`x_offset + ${se}`)} * ${Q.getByOffset(`w_offset + ${se}`)}`;re+=";"}else if(m===2){if(b!==2)throw new Error(`Invalid inputChannelsRemainder ${b}.`);re+=`
          let xValue = ${Y.getByOffset("x_offset")};
          let wValue = ${Q.getByOffset("w_offset")};
          dotProd = dotProd + dot(xValue, wValue);`}return re},ie=`
            let outputIndices = ${me.offsetToIndices(`global_idx * ${v}`)};
            let batch = ${me.indicesGet("outputIndices",0)};
            let d1 = ${me.indicesGet("outputIndices",L)};
            let r = ${me.indicesGet("outputIndices",H)};
            let c = ${me.indicesGet("outputIndices",ee)};
            let dyCorner = vec2<i32>(i32(r), i32(c)) - uniforms.pads;
            let dyRCorner = dyCorner.x;
            let dyCCorner = dyCorner.y;
            let groupId = d1 / uniforms.output_channels_per_group;
            let wOutChannel = d1 - groupId * uniforms.output_channels_per_group;
            // Convolve dy(?, ?, d2) with w(:, :, d1, d2) to compute dx(xR, xC, d1).
            // ? = to be determined. : = across all values in that axis.
            var dotProd = ${me.type.value}(0.0);
            var wR: u32 = 0;
            if (uniforms.dilations.x == 1) {
              // Minimum wR >= 0 that satisfies (dyRCorner + wR) % (uniforms.strides.x) == 0
              wR = u32(((dyRCorner + i32(uniforms.strides.x) - 1) / i32(uniforms.strides.x)) * i32(uniforms.strides.x) - dyRCorner);
            }
            for (; wR < uniforms.effective_filter_dims.x; wR = wR + 1) {
              if (wR % uniforms.dilations.x != 0) {
                continue;
              }
              let dyR = (${ne}(dyRCorner) + ${ne}(wR)) / ${ne}(uniforms.strides[0]);
              let wRPerm = uniforms.filter_dims.x - 1 - wR / uniforms.dilations.x;
              if (dyR < 0.0 || dyR >= ${ne}(uniforms.Dy_shape[${H}]) || fract(dyR) > 0.0 ||
                  wRPerm < 0) {
                continue;
              }
              let idyR: u32 = u32(dyR);
              var wC: u32 = 0;
              if (uniforms.dilations.y == 1) {
                // Minimum wC >= 0 that satisfies (dyCCorner + wC) % (uniforms.strides.y) == 0
                wC = u32(((dyCCorner + i32(uniforms.strides.y) - 1) / i32(uniforms.strides.y)) * i32(uniforms.strides.y) - dyCCorner);
              }
              for (; wC < uniforms.effective_filter_dims.y; wC = wC + 1) {
                if (wC % uniforms.dilations.y != 0) {
                  continue;
                }
                let dyC = (${ne}(dyCCorner) + ${ne}(wC)) / ${ne}(uniforms.strides.y);
                let wCPerm = uniforms.filter_dims.y - 1 - wC / uniforms.dilations.y;
                if (dyC < 0.0 || dyC >= ${ne}(uniforms.Dy_shape[${ee}]) ||
                    fract(dyC) > 0.0 || wCPerm < 0) {
                  continue;
                }
                let idyC: u32 = u32(dyC);
                var inputChannel = groupId * uniforms.input_channels_per_group;
                ${g?`
                var x_offset = ${Y.indicesToOffset(`${Y.type.indices}(batch, idyR, idyC, inputChannel)`)} / ${m};
                var w_offset = ${Q.indicesToOffset(`${Q.type.indices}(wRPerm, wCPerm, inputChannel, wOutChannel)`)} / ${I};
                  `:""}
                for (var d2: u32 = 0; d2 < uniforms.input_channels_per_group_int; d2 = d2 + ${g?4:m}) {
                  ${_e()}
                  inputChannel = inputChannel + ${g?4:m};
                }
                ${j()}
                wC = wC + uniforms.strides.y - 1;
              }
              wR = wR + uniforms.strides[0] - 1;
            }
            let value = dotProd${a?` + bias[d1 / ${v}]`:""};
            ${me.setByOffset("global_idx","value")};
          `;return`
    ${X.registerUniforms(oe).declareVariables(...Te,me)}
      ${X.mainStart()}
      ${X.guardAgainstOutOfBoundsWorkgroupSizes("uniforms.output_size")};
    ${ie}}`};return{name:"ConvTranspose2D",shaderCache:{hint:`${t.cacheKey};${m}${I}${v}${g}${b}`,inputDependencies:k},getRunData:()=>({dispatchGroup:{x:S[0],y:S[1],z:S[2]},outputs:[{dims:r?r(n):n,dataType:e[0].dataType}],programUniforms:T}),getShaderSource:K}}}),U_=Z(()=>{"use strict";P_(),Lr(),gr(),zd=(e,t,r,a,n,i)=>(e-1)*t+r+(a-1)*n+1-i,Cd=(e,t,r,a,n)=>{let i=Math.floor(e/2);t==="SAME_UPPER"?(r[a]=i,r[n]=e-i):t==="SAME_LOWER"&&(r[a]=e-i,r[n]=i)},Ad=(e,t,r,a,n,i,s,u,d,c)=>{let m=e.length-2,g=c.length===0;d.length<m&&d.push(...Array(m-d.length).fill(0));let y=e[0],b=t[u?3:1]*n;for(let v=0,I=e.length-m-(u?1:0);v<m;++v,++I){let z=e[I],S=g?z*s[v]:c[v],k=zd(z,s[v],i[v],t[I],r[v],S);Cd(k,a,i,v,v+m),g&&c.push(s[v]*(z-1)+d[v]+(t[I]-1)*r[v]+1-i[v]-i[v+m])}c.splice(0,0,y),c.splice(u?3:1,0,b)},Zi=(e,t)=>{let r=e.kernelShape.slice();if(e.kernelShape.length===0||e.kernelShape.reduce((g,y)=>g*y,1)===0){r.length=0;for(let g=2;g<t[1].dims.length;++g)r.push(t[1].dims[g])}let a=e.format==="NHWC";r.splice(0,0,t[1].dims[0]),r.splice(a?3:1,0,t[1].dims[1]);let n=e.pads.slice(),i=e.outputShape.slice(),s=e.outputPadding.slice(),u=t[0].dims,d=e.dilations.slice();if(d.reduce((g,y)=>g+y,0)===0){let g=t[0].dims.length-2;d=new Array(g).fill(1)}let c=e.strides.slice();if(c.reduce((g,y)=>g+y,0)===0){let g=t[0].dims.length-2;c=new Array(g).fill(1)}Ad(u,r,d,e.autoPad,e.group,n,c,a,s,i);let m=Object.assign({},e);return Object.assign(m,{kernelShape:r,pads:n,outputPadding:s,outputShape:i,dilations:d,strides:c}),m},Zm=e=>{let t=so(e),r=e.format,a=["NOTSET","VALID","SAME_UPPER","SAME_LOWER"][typeof e.autoPad>"u"?0:e.autoPad],n=e.dilations,i=e.group??1,s=e.kernelShape,u=e.pads,d=e.strides,c=e.wIsConst(),m=e.outputPadding,g=e.outputShape;return{autoPad:a,format:r,dilations:n,group:i,kernelShape:s,outputPadding:m,outputShape:g,pads:u,strides:d,wIsConst:c,...t,cacheKey:`${e.format};${t.activation};`}},Rd=(e,t)=>{if(!e||e.length!==2&&e.length!==3)throw new Error("Conv requires 2 or 3 inputs");if(e[0].dims.length!==4&&e[0].dims.length!==3)throw new Error("currently only support 2-dimensional conv");if(e[0].dims.length!==e[1].dims.length)throw new Error("filter does not have same dimension as input");let r=e[0].dims[t.format==="NHWC"?e[0].dims.length-1:1],a=e[1].dims[0];if(r!==a)throw new Error("FILTER_IN_CHANNEL should be equal to DATA_CHANNEL");let n=e[1].dims[1]*t.group;if(e.length===3&&(e[2].dims.length!==1||e[2].dims[0]!==n))throw new Error("invalid bias");let i=e[0].dims.length-2;if(t.dilations.reduce((s,u)=>s+u,0)>0&&t.dilations.length!==i)throw new Error(`dilations should be ${i}D`);if(t.strides.reduce((s,u)=>s+u,0)>0&&t.strides.length!==i)throw new Error(`strides should be ${i}D`);if(t.pads.reduce((s,u)=>s+u,0)>0&&t.pads.length!==i*2)throw new Error(`pads should be ${i*2}D`);if(t.outputPadding.length!==i&&t.outputPadding.length!==0)throw new Error(`output_padding should be ${i}D`);if(t.kernelShape.reduce((s,u)=>s+u,0)>0&&t.kernelShape.length!==0&&t.kernelShape.length!==e[1].dims.length-2)throw new Error("invalid kernel shape");if(t.outputShape.length!==0&&t.outputShape.length!==e[0].dims.length-2)throw new Error("invalid output shape")},Yi=(e,t,r,a)=>{let n=e.kernelCustomData.wT??e.compute(bt(t[1],[2,3,0,1]),{inputs:[1],outputs:[r.wIsConst?-2:-1]})[0];r.wIsConst&&!e.kernelCustomData.wT&&(e.kernelCustomData.wT=n);let i=[t[0],n];t.length===3&&i.push(t[2]),e.compute(Km(i,r,a),{inputs:i})},Od=(e,t)=>{let r=t.format==="NHWC",a=[e.inputs[0].reshape(r?[e.inputs[0].dims[0],1,e.inputs[0].dims[1],e.inputs[0].dims[2]]:[e.inputs[0].dims[0],e.inputs[0].dims[1],1,e.inputs[0].dims[2]]),e.inputs[1].reshape([e.inputs[1].dims[0],e.inputs[1].dims[1],1,e.inputs[1].dims[2]])];e.inputs.length===3&&a.push(e.inputs[2]);let n=t.kernelShape;(n.length===0||n[0]===0)&&(n=[e.inputs[1].dims[2]]);let i=t.dilations;(i.length===0||i[0]===0)&&(i=[1]);let s=t.strides;(s.length===0||s[0]===0)&&(s=[1]);let u=t.pads;u.length===0&&(u=[0,0]),u=[0,u[0],0,u[1]],s=[1].concat(s),i=[1].concat(i),n=[1].concat(n);let d=t.outputPadding;d=[0].concat(d);let c=Zi({...t,pads:u,strides:s,dilations:i,kernelShape:n,outputPadding:d},a);Yi(e,a,c,m=>r?[m[0],m[2],m[3]]:[m[0],m[1],m[3]])},Ym=(e,t)=>{if(Rd(e.inputs,t),e.inputs[0].dims.length===3)Od(e,t);else{let r=Zi(t,e.inputs);Yi(e,e.inputs,r)}}}),L_=Z(()=>{"use strict";ge(),ve(),tt(),be(),Dd=(e,t,r,a)=>{let n=q.size(t),i=t.length,s=G("input",e,i),u=ue("output",e,i),d=r.dataType===6?r.getInt32Array()[0]:Number(r.getBigInt64Array()[0]),c=q.normalizeAxis(d,i),m=g=>{let y=` i32(${s.indicesGet("inputIndices","uniforms.axis")}) `,b=de("uniforms.input_shape","uniforms.axis",i),v=a.reverse?y+(a.exclusive?" + 1":""):"0",I=a.reverse?b:y+(a.exclusive?"":" + 1");return`
                ${g.registerUniform("outputSize","u32").registerUniform("axis","u32").declareVariables(s,u)}
                ${g.mainStart()}
                  ${g.guardAgainstOutOfBoundsWorkgroupSizes("uniforms.outputSize")}
                  var inputIndices = ${u.offsetToIndices("global_idx")};
                  var sum = ${u.type.value}(0);
                  let first : i32 = ${v};
                  let last : i32 = ${I};
                  for (var i : i32 = first; i < last; i++) {
                    ${s.indicesSet("inputIndices","uniforms.axis","u32(i)")};
                    sum = sum + ${s.getByIndices("inputIndices")};
                  }
                  ${u.setByOffset("global_idx","sum")};
                }`};return{name:"CumSum",shaderCache:{hint:a.cacheKey,inputDependencies:["rank"]},getRunData:()=>({outputs:[{dims:t,dataType:e}],dispatchGroup:{x:Math.ceil(n/64)},programUniforms:[{type:12,data:n},{type:12,data:c},...ce(t,t)]}),getShaderSource:m}},Xm=(e,t)=>{let r=e.inputs[0].dims,a=e.inputs[0].dataType,n=e.inputs[1];e.compute(Dd(a,r,n,t),{inputs:[0]})},Qm=e=>{let t=e.exclusive===1,r=e.reverse===1;return Le({exclusive:t,reverse:r})}}),F_=Z(()=>{"use strict";ge(),ve(),tt(),be(),Bd=e=>{if(!e||e.length!==1)throw new Error("DepthToSpace requires 1 input.");if(e[0].dims.length!==4)throw new Error("DepthToSpace requires 4D input.")},Md=(e,t,r,a)=>{let n=[];n.push(`fn perm(i: ${a.type.indices}) -> ${r.type.indices} {
    var a: ${r.type.indices};`);for(let i=0;i<t;++i)n.push(r.indicesSet("a",e[i],`i[${i}]`));return n.push("return a;}"),n.join(`
`)},Nd=(e,t)=>{let r,a,n,i,s,u,d=t.format==="NHWC",c=t.blocksize,m=t.mode==="DCR";d?([r,a,n,i]=e.dims,s=m?[r,a,n,c,c,i/c**2]:[r,a,n,i/c**2,c,c],u=m?[0,1,3,2,4,5]:[0,1,4,2,5,3]):([r,a,n,i]=[e.dims[0],e.dims[2],e.dims[3],e.dims[1]],s=m?[r,c,c,i/c**2,a,n]:[r,i/c**2,c,c,a,n],u=m?[0,3,4,1,5,2]:[0,1,4,2,5,3]);let g=e.reshape(s),y=g.dims.length,b=e.dataType,v=G("a",b,y),I=ue("output",b,y),z=S=>`
  ${S.registerUniform("output_size","u32").declareVariables(v,I)}

  ${Md(u,y,v,I)}

  ${S.mainStart()}
    ${S.guardAgainstOutOfBoundsWorkgroupSizes("uniforms.output_size")}

    let indices = ${I.offsetToIndices("global_idx")};
    let aIndices = perm(indices);

    ${I.setByOffset("global_idx",v.getByIndices("aIndices"))}
  }`;return{name:"DepthToSpace",shaderCache:{hint:`${e.dims};${t.blocksize};${t.mode}`,inputDependencies:["rank"]},getRunData:S=>{let k=d?[r,a*c,n*c,i/c**2]:[r,i/c**2,a*c,n*c],R=q.size(k),C=g.dims,D=q.sortBasedOnPerm(C,u);return{outputs:[{dims:k,dataType:S[0].dataType}],dispatchGroup:{x:Math.ceil(R/64)},programUniforms:[{type:12,data:R},...ce(C,D)]}},getShaderSource:z}},Jm=(e,t)=>{Bd(e.inputs),e.compute(Nd(e.inputs[0],t))},eh=e=>Le({blocksize:e.blocksize,mode:e.mode,format:e.format})}),q_=Z(()=>{"use strict";ge(),ve(),tt(),be(),Jt=256,Ea=512,Sn=2*Math.PI,Xi=e=>{let t=[],r=e;for(let a of[4,2,3,5])for(;r%a===0;)t.push(a),r/=a;return r===1?t:void 0},dr=e=>{let t=e.toPrecision(9);return/[.eE]/.test(t)?t:`${t}.0`},Pd=(e,t,r,a,n)=>{let i=r/e,s=Ea-a,u=c=>`smem[${s}u + base + ${c*t}u]`,d=`  for (var t = local_idx; t < ${i}u; t += ${Jt}u) {
`;d+=`    let twiddleIndex = t % ${t}u;
    let angleUnit = f32(twiddleIndex);
`,d+=`    var leg: array<vec2<f32>, 5>;
`;for(let c=0;c<e;c++){let m=`${a}u + t + ${c*i}u`;if(c===0)d+=`    leg[0] = smem[${m}];
`;else{let g=n*Sn*c/(e*t);d+=`    { let a = ${dr(g)} * angleUnit; leg[${c}] = cmul(smem[${m}], vec2<f32>(cos(a), sin(a))); }
`}}if(d+=`    let base = (t / ${t}u) * ${t*e}u + twiddleIndex;
`,e===2)d+=`    ${u(0)} = leg[0] + leg[1];
    ${u(1)} = leg[0] - leg[1];
`;else if(e===4){let c=n<0?"vec2<f32>(oddDiff.y, -oddDiff.x)":"vec2<f32>(-oddDiff.y, oddDiff.x)";d+=`    let evenSum = leg[0] + leg[2]; let evenDiff = leg[0] - leg[2];
`,d+=`    let oddSum = leg[1] + leg[3]; let oddDiff = leg[1] - leg[3];
`,d+=`    let oddRot = ${c};
`,d+=`    ${u(0)} = evenSum + oddSum;
    ${u(1)} = evenDiff + oddRot;
`,d+=`    ${u(2)} = evenSum - oddSum;
    ${u(3)} = evenDiff - oddRot;
`}else for(let c=0;c<e;c++){let m=["leg[0]"];for(let g=1;g<e;g++){let y=n*Sn*(g*c)/e,b=dr(Math.cos(y)),v=dr(Math.sin(y));m.push(`vec2<f32>(leg[${g}].x*${b} - leg[${g}].y*${v}, leg[${g}].x*${v} + leg[${g}].y*${b})`)}d+=`    ${u(c)} = ${m.join(" + ")};
`}return`${d}  }
  workgroupBarrier();
`},Ud=(e,t,r)=>{let a="",n=1,i=0;for(let s of e)a+=Pd(s,n,t,i,r),n*=s,i=Ea-i;return{code:a,resultOffset:i}},Ld=(e,t,r,a,n)=>{let i=e.dims,s=i.length,u=i[s-1],d=i[t],c=r&&a?(d-1)*2:d;n!==void 0&&(c=n);let m=r&&a?1:2,g=a&&!r?Math.floor(c/2)+1:c,y=i.slice();y[t]=g,y[s-1]=m;let b=1;for(let I=t+1;I<s-1;I++)b*=i[I];let v=q.size(i)/u/d;return{dataType:e.dataType,outputDims:y,length:c,signalLength:d,inner:b,batch:v,inputComponents:u,outputComponents:m,outputLength:g,inverse:r,onesided:a}},Qi=(e,t)=>[t,e.length,e.inputComponents,e.outputComponents,e.inverse,e.onesided].join(";"),Ji=e=>[{type:12,data:e.batch},{type:12,data:e.signalLength},{type:12,data:e.inner},{type:12,data:e.outputLength}],es=(e,t,r)=>e.registerUniform("batch","u32").registerUniform("signalLength","u32").registerUniform("inner","u32").registerUniform("outputLength","u32").declareVariables(t,r),Fd=e=>{let{dataType:t,length:r,inputComponents:a,outputComponents:n,inverse:i,onesided:s}=e,u=it(t),d=i?1:-1,c=i?1/r:1,m=Xi(r),g=y=>{let b=G("x",t,[1]),v=ue("y",t,[1]),I=D=>{let M=`inBase + (${D}) * uniforms.inner * ${a}u`,N=`f32(${b.getByOffset(M)})`,T=a===2?`f32(${b.getByOffset(`${M} + 1u`)})`:"0.0";return`vec2<f32>(${N}, ${T})`},z;if(i&&s){let D=Math.floor(r/2)+1,M=r%2===0?`select(provided, provided - 1u, provided == ${D}u)`:"provided";z=`
    let provided = min(uniforms.signalLength, ${D}u);
    for (var i = local_idx; i < ${r}u; i += ${Jt}u) {
      if (i < provided) { smem[i] = ${I("i")}; } else { smem[i] = vec2<f32>(0.0); }
    }
    workgroupBarrier();
    for (var k = local_idx + 1u; k < ${M}; k += ${Jt}u) {
      let h = smem[k];
      smem[${r}u - k] = vec2<f32>(h.x, -h.y);
    }
    workgroupBarrier();`}else z=`
    let loadCount = min(uniforms.signalLength, ${r}u);
    for (var i = local_idx; i < ${r}u; i += ${Jt}u) {
      if (i < loadCount) { smem[i] = ${I("i")}; } else { smem[i] = vec2<f32>(0.0); }
    }
    workgroupBarrier();`;let{code:S,resultOffset:k}=Ud(m,r,d),R=c===1?`smem[${k}u + i]`:`smem[${k}u + i] * ${dr(c)}`,C=n===2?v.setByOffset("off + 1u",`${u}(v.y)`):"";return`
  ${es(y,b,v)}
  var<workgroup> smem: array<vec2<f32>, ${2*Ea}>;
  fn cmul(a: vec2<f32>, b: vec2<f32>) -> vec2<f32> {
    return vec2<f32>(a.x * b.x - a.y * b.y, a.x * b.y + a.y * b.x);
  }
  ${y.mainStart(Jt)}
    let row = workgroup_index;
    if (row >= uniforms.batch) { return; }
    let outer = row / uniforms.inner;
    let within = row % uniforms.inner;
    let inBase = (outer * uniforms.signalLength * uniforms.inner + within) * ${a}u;
    let outBase = (outer * uniforms.outputLength * uniforms.inner + within) * ${n}u;
    ${z}
${S}    for (var i = local_idx; i < uniforms.outputLength; i += ${Jt}u) {
      let v = ${R};
      let off = outBase + i * uniforms.inner * ${n}u;
      ${v.setByOffset("off",`${u}(v.x)`)}
      ${C}
    }
  }`};return{name:"DFT",shaderCache:{hint:Qi(e,"fft"),inputDependencies:["type"]},getShaderSource:g,getRunData:()=>({outputs:[{dims:e.outputDims,dataType:t}],programUniforms:Ji(e),dispatchGroup:{x:e.batch}})}},qd=e=>{let{dataType:t,length:r,inputComponents:a,outputComponents:n,inverse:i,onesided:s}=e,u=it(t),d=i?1:-1,c=i?1/r:1,m=g=>{let y=G("x",t,[1]),b=ue("y",t,[1]),v=R=>{let C=`inBase + (${R}) * uniforms.inner * ${a}u`,D=`f32(${y.getByOffset(C)})`,M=a===2?`f32(${y.getByOffset(`${C} + 1u`)})`:"0.0";return`vec2<f32>(${D}, ${M})`},I=i&&s?`fn spectrum(inBase: u32, k: u32) -> vec2<f32> {
    let provided = min(uniforms.signalLength, ${Math.floor(r/2)+1}u);
    if (k < provided) { return ${v("k")}; }
    let m = ${r}u - k;
    if (m < provided) {
      let h = ${v("m")};
      return vec2<f32>(h.x, -h.y);
    }
    return vec2<f32>(0.0, 0.0);
  }`:`fn spectrum(inBase: u32, n: u32) -> vec2<f32> {
    if (n < uniforms.signalLength) { return ${v("n")}; }
    return vec2<f32>(0.0, 0.0);
  }`,z=`
      let angle = ${dr(d*Sn)} * f32(knMod) / ${dr(r)};
      acc += cmul(spectrum(inBase, n), vec2<f32>(cos(angle), sin(angle)));
      knMod += k;
      if (knMod >= ${r}u) { knMod -= ${r}u; }`,S=n===2?b.setByOffset("off + 1u",`${u}(v.y)`):"",k=c===1?"acc":`acc * ${dr(c)}`;return`
  ${es(g,y,b)}
  fn cmul(a: vec2<f32>, b: vec2<f32>) -> vec2<f32> {
    return vec2<f32>(a.x * b.x - a.y * b.y, a.x * b.y + a.y * b.x);
  }
  ${I}
  ${g.mainStart(Jt)}
    let row = workgroup_index;
    if (row >= uniforms.batch) { return; }
    let outer = row / uniforms.inner;
    let within = row % uniforms.inner;
    let inBase = (outer * uniforms.signalLength * uniforms.inner + within) * ${a}u;
    let outBase = (outer * uniforms.outputLength * uniforms.inner + within) * ${n}u;
    for (var k = local_idx; k < uniforms.outputLength; k += ${Jt}u) {
      var acc = vec2<f32>(0.0, 0.0);
      var knMod = 0u;
      for (var n = 0u; n < ${r}u; n++) {${z}
      }
      let v = ${k};
      let off = outBase + k * uniforms.inner * ${n}u;
      ${b.setByOffset("off",`${u}(v.x)`)}
      ${S}
    }
  }`};return{name:"DFT",shaderCache:{hint:Qi(e,"direct"),inputDependencies:["type"]},getShaderSource:m,getRunData:()=>({outputs:[{dims:e.outputDims,dataType:t}],programUniforms:Ji(e),dispatchGroup:{x:e.batch}})}},ts=e=>{if(!e||e.dataType===0)return;if(q.size(e.dims)!==1)throw new Error("DFT optional scalar inputs must have exactly 1 element.");if(e.dataType===6)return e.getInt32Array()[0];let t=Number(e.getBigInt64Array()[0]);if(!Number.isSafeInteger(t))throw new Error("DFT optional scalar inputs are out of JavaScript safe integer range.");return t},Wd=e=>{if(!e||e.length<1)throw new Error("DFT requires at least 1 input.");let t=e[0].dims;if(t.length<2)throw new Error("DFT input must have at least 2 dimensions.");let r=t[t.length-1];if(r!==1&&r!==2)throw new Error("DFT input's innermost dimension must be 1 (real) or 2 (complex).")},th=(e,t)=>{Wd(e.inputs);let r=e.inputs[0],a=r.dims.length,n=t.inverse!==0,i=t.onesided!==0,s=ts(e.inputs[1]);if(s!==void 0&&s<=0)throw new Error("dft_length must be greater than zero.");let u=q.normalizeAxis(ts(e.inputs[2])??t.axis,a);if(u===a-1)throw new Error("DFT axis must refer to a signal dimension, not the innermost (real/imaginary) dimension.");if(n&&i&&r.dims[a-1]!==2)throw new Error("Inverse one-sided DFT (IRFFT) requires complex-valued input (innermost dimension 2).");let d=Ld(r,u,n,i,s);if(d.length<=0)throw new Error(`Invalid DFT length: ${d.length}`);let c=d.length<=Ea&&Xi(d.length)!==void 0?Fd(d):qd(d);e.compute(c,{inputs:[0]})},rh=e=>Le({axis:e.axis??1,inverse:e.inverse??0,onesided:e.onesided??0})}),W_=Z(()=>{"use strict";ge(),ve(),tt(),be(),En="[a-zA-Z]|\\.\\.\\.",Ta="("+En+")+",rs="^"+Ta+"$",Gd="("+Ta+",)*"+Ta,Vd="^"+Gd+"$",Hd=class{constructor(e=-1){this.symbolToIndices=new Map,this.inputIndex=e}addSymbol(e,t){let r=this.symbolToIndices.get(e);r===void 0?r=[t]:r.push(t),this.symbolToIndices.set(e,r)}},jd=class{constructor(e,t){this.equation=t,this.hasEllipsis=!1,this.symbolToInfo=new Map,this.lhs=new Array,this.outputDims=[];let[r,a]=t.includes("->")?t.split("->",2):[t,""];if(!r.match(RegExp(Vd)))throw new Error("Invalid LHS term");if(r.split(",").forEach((n,i)=>{let s=e[i].dims.slice();if(!n.match(RegExp(rs)))throw new Error("Invalid LHS term");let u=this.processTerm(n,!0,s,i);this.lhs.push(u)}),a==="")a+=[...this.symbolToInfo.entries()].filter(([n,i])=>i.count===1||n==="...").map(([n])=>n).join("");else if(!a.match(RegExp(Ta)))throw new Error("Invalid RHS");a.match(RegExp(En,"g"))?.forEach(n=>{if(n==="...")this.outputDims=this.outputDims.concat(this.ellipsisDims);else{let i=this.symbolToInfo.get(n);if(i===void 0)throw new Error("Invalid RHS symbol");this.outputDims.push(i.dimValue)}}),this.rhs=this.processTerm(a,!1,this.outputDims)}addSymbol(e,t,r){let a=this.symbolToInfo.get(e);if(a!==void 0){if(a.dimValue!==t&&a.count!==1)throw new Error("Dimension mismatch");a.count++,a.inputIndices.push(r)}else a={count:1,dimValue:t,inputIndices:[r]};this.symbolToInfo.set(e,a)}processTerm(e,t,r,a=-1){let n=r.length,i=!1,s=[],u=0;if(!e.match(RegExp(rs))&&!t&&e!=="")throw new Error("Invalid LHS term");let d=e.match(RegExp(En,"g")),c=new Hd(a);return d?.forEach((m,g)=>{if(m==="..."){if(i)throw new Error("Only one ellipsis is allowed per input term");i=!0;let y=n-d.length+1;if(y<0)throw new Error("Ellipsis out of bounds");if(s=r.slice(u,u+y),this.hasEllipsis){if(this.ellipsisDims.length!==s.length||this.ellipsisDims.toString()!==s.toString())throw new Error("Ellipsis dimensions mismatch")}else if(t)this.hasEllipsis=!0,this.ellipsisDims=s;else throw new Error("Ellipsis must be specified in the LHS");for(let b=0;b<s.length;b++){let v=String.fromCharCode(48+b);c.addSymbol(v,g+b),this.addSymbol(v,r[u++],a)}}else c.addSymbol(m,g+(this.hasEllipsis?this.ellipsisDims.length-1:0)),this.addSymbol(m,r[u++],a)}),c}},as=e=>e+"_max",Kd=(e,t,r,a)=>{let n=e.map(c=>c.length).map((c,m)=>G(`input${m}`,t,c)),i=q.size(a),s=ue("output",t,a.length),u=[...r.symbolToInfo.keys()].filter(c=>!r.rhs.symbolToIndices.has(c)),d=c=>{let m=[],g="var prod = 1.0;",y="var sum = 0.0;",b="sum += prod;",v=[],I=[],z=[],S=[],k=r.symbolToInfo.size===r.rhs.symbolToIndices.size;r.symbolToInfo.forEach((C,D)=>{if(r.rhs.symbolToIndices.has(D)){let M=r.rhs.symbolToIndices.get(D)?.[0];M!==void 0&&r.lhs.forEach((N,T)=>{if(C.inputIndices.includes(T)){let K=N.symbolToIndices.get(D);if(K===void 0)throw new Error("Invalid symbol error");K.forEach(X=>{m.push(`${n[T].indicesSet(`input${T}Indices`,X,s.indicesGet("outputIndices",M))}`)})}})}else r.lhs.forEach((M,N)=>{if(C.inputIndices.includes(N)){let T=M.symbolToIndices.get(D);if(T===void 0)throw new Error("Invalid symbol error");T.forEach(K=>{v.push(`${n[N].indicesSet(`input${N}Indices`,K,`${D}`)}`)}),S.push(`prod *= ${n[N].getByIndices(`input${N}Indices`)};`)}}),I.push(`for(var ${D}: u32 = 0; ${D} < uniforms.${as(D)}; ${D}++) {`),z.push("}")});let R=k?[...m,`let sum = ${n.map((C,D)=>C.getByIndices(`input${D}Indices`)).join(" * ")};`]:[...m,y,...I,...v,g,...S,b,...z];return`
            ${c.registerUniforms(u.map(C=>({name:`${as(C)}`,type:"u32"}))).registerUniform("outputSize","u32").declareVariables(...n,s)}

            ${c.mainStart()}
            ${c.guardAgainstOutOfBoundsWorkgroupSizes("uniforms.outputSize")}
            var outputIndices = ${s.offsetToIndices("global_idx")};
            ${n.map((C,D)=>`var input${D}Indices: ${n[D].type.indices};`).join(`
`)}
            ${R.join(`
`)};
            ${s.setByOffset("global_idx","sum")};
          }`};return{name:"Einsum",shaderCache:{hint:r.equation,inputDependencies:e.map(()=>"rank")},getRunData:()=>{let c=u.filter(g=>r.symbolToInfo.has(g)).map(g=>({type:12,data:r.symbolToInfo.get(g)?.dimValue||0}));c.push({type:12,data:i});let m=e.map((g,y)=>[...ce(g)]).reduce((g,y)=>g.concat(y),c);return m.push(...ce(a)),{outputs:[{dims:a,dataType:t}],dispatchGroup:{x:Math.ceil(i/64)},programUniforms:m}},getShaderSource:d}},ah=(e,t)=>{let r=new jd(e.inputs,t.equation),a=r.outputDims,n=e.inputs.map((i,s)=>i.dims);e.compute(Kd(n,e.inputs[0].dataType,r,a))},nh=e=>{let t=e.equation.replace(/\s+/g,"");return Le({equation:t})}}),G_=Z(()=>{"use strict";ge(),ve(),be(),Zd=e=>{if(!e||e.length!==2)throw new Error("Expand requires 2 input.");let t=e[0].dims,r=Array.from(e[1].getBigInt64Array(),Number),a=r.length<t.length?0:r.length-t.length,n=t.length<r.length?0:t.length-r.length;for(;a<r.length&&n<t.length;++a,++n)if(r[a]!==t[n]&&r[a]!==1&&t[n]!==1)throw new Error("Expand requires shape to be broadcastable to input")},ns=(e,t)=>{let r=e.length-t.length,a=[];for(let n=0;n<r;++n)a.push(e[n]);for(let n=0;n<t.length;++n)a.push(t[n]===1?e[n+r]:t[n]);return a},Yd=(e,t)=>e.length>t.length?ns(e,t):ns(t,e),Xd=e=>{let t=e[0].dims,r=Array.from(e[1].getBigInt64Array(),Number),a=Yd(t,r),n=e[0].dataType,i=n===9||q.size(t)===1,s=n===9||t.length>0&&t[t.length-1]%4===0?4:1,u=i||a.length>0&&a[a.length-1]%4===0?4:1,d=Math.ceil(q.size(a)/u),c=g=>{let y=G("input",n,t.length,s),b=ue("output",n,a.length,u),v;if(n===9){let I=(z,S,k="")=>`
          let outputIndices${S} = ${b.offsetToIndices(`outputOffset + ${S}u`)};
          let offset${S} = ${y.broadcastedIndicesToOffset(`outputIndices${S}`,b)};
          let index${S} = offset${S} / 4u;
          let component${S} = offset${S} % 4u;
          ${z}[${S}] = ${k}(${y.getByOffset(`index${S}`)}[component${S}]);
        `;v=`
        let outputOffset = global_idx * ${u};
        var data = vec4<u32>(0);
        ${I("data",0,"u32")}
        ${I("data",1,"u32")}
        ${I("data",2,"u32")}
        ${I("data",3,"u32")}
        ${b.setByOffset("global_idx","data")}
      }`}else v=`
        let outputIndices = ${b.offsetToIndices(`global_idx * ${u}`)};
        let inputOffset = ${y.broadcastedIndicesToOffset("outputIndices",b)};
        let data = ${b.type.value}(${y.getByOffset(`inputOffset / ${s}`)});
        ${b.setByOffset("global_idx","data")}
      }`;return`
    ${g.registerUniform("vec_size","u32").declareVariables(y,b)}
    ${g.mainStart()}
    ${g.guardAgainstOutOfBoundsWorkgroupSizes("uniforms.vec_size")}
    ${v}`},m=[{type:12,data:d},...ce(t,a)];return{name:"Expand",shaderCache:{hint:`${a.length};${s}${u}`,inputDependencies:["rank"]},getShaderSource:c,getRunData:()=>({outputs:[{dims:a,dataType:e[0].dataType}],dispatchGroup:{x:Math.ceil(d/64)},programUniforms:m})}},ih=e=>{Zd(e.inputs),e.compute(Xd(e.inputs),{inputs:[0]})}}),V_=Z(()=>{"use strict";ge(),ve(),be(),io(),Qd=e=>{let t=e[0].dataType,r=q.size(e[0].dims),a=q.size(e[1].dims),n=a%4===0,i=s=>{let u=G("x",t,[1],4),d=G("bias",t,[1],4),c=ue("y",t,[1],4),m=[{name:"output_vec_size",type:"u32"},{name:"bias_size",type:"u32"}],g=b=>`
      let bias${b}_offset: u32 = (global_idx * 4 + ${b}) % uniforms.bias_size;
      let bias${b} = ${d.getByOffset(`bias${b}_offset / 4`)}[bias${b}_offset % 4];`,y=n?`
      let bias = ${d.getByOffset("global_idx % (uniforms.bias_size / 4)")};`:`${g(0)}${g(1)}${g(2)}${g(3)}
      let bias = ${u.type.value}(bias0, bias1, bias2, bias3);`;return`${s.registerUniforms(m).declareVariables(u,d,c)}

    ${Cs(it(t))}

    ${s.mainStart(ta)}
      ${s.guardAgainstOutOfBoundsWorkgroupSizes("uniforms.output_vec_size")}

      let x = ${u.getByOffset("global_idx")};
      ${y}
      let x_in = x + bias;
      ${c.setByOffset("global_idx",As("x_in"))}
    }`};return{name:"FastGeluWithBias",shaderCache:{hint:`${n}`,inputDependencies:["type","type"]},getShaderSource:i,getRunData:s=>({outputs:[{dims:s[0].dims,dataType:s[0].dataType}],programUniforms:[{type:12,data:Math.ceil(r/4)},{type:12,data:a}],dispatchGroup:{x:Math.ceil(r/ta/4)}})}},sh=e=>{e.inputs.length<2||q.size(e.inputs[1].dims)===0?km(e):e.compute(Qd(e.inputs))}}),H_=Z(()=>{"use strict";ge(),ve(),tt(),be(),Jd=e=>{if(!e||e.length!==2)throw new Error("Gather requires 2 inputs.")},ep=(e,t)=>{let r=e[0].dims,a=e[1].dims,n=r.length,i=q.normalizeAxis(t.axis,n),s=r.slice(0);s.splice(i,1,...a);let u=r[i],d=e[0].dataType===9?4:1,c=Math.ceil(q.size(s)/d),m=[{type:12,data:c},{type:6,data:u},{type:12,data:i},...ce(e[0].dims,e[1].dims,s)],g=y=>{let b=G("data",e[0].dataType,e[0].dims.length,d),v=G("inputIndices",e[1].dataType,e[1].dims.length),I=ue("output",e[0].dataType,s.length,d),z=k=>{let R=a.length,C=`var indicesIndices${k}  = ${v.type.indices}(0);`;for(let D=0;D<R;D++)C+=`${R>1?`indicesIndices${k}[${D}]`:`indicesIndices${k}`} = ${s.length>1?`outputIndices${k}[uniforms.axis + ${D}]`:`outputIndices${k}`};`;C+=`
          var idx${k} = ${v.getByIndices(`indicesIndices${k}`)};
          if (idx${k} < 0) {
            idx${k} = idx${k} + uniforms.axisDimLimit;
          }
          var dataIndices${k} : ${b.type.indices};
        `;for(let D=0,M=0;D<n;D++)D===i?(C+=`${n>1?`dataIndices${k}[${D}]`:`dataIndices${k}`} = u32(idx${k});`,M+=R):(C+=`${n>1?`dataIndices${k}[${D}]`:`dataIndices${k}`} = ${s.length>1?`outputIndices${k}[${M}]`:`outputIndices${k}`};`,M++);return C},S;if(e[0].dataType===9){let k=(R,C,D="")=>`
          let outputIndices${C} = ${I.offsetToIndices(`outputOffset + ${C}u`)};
          ${z(C)};
          let offset${C} = ${b.indicesToOffset(`dataIndices${C}`)};
          let index${C} = offset${C} / 4u;
          let component${C} = offset${C} % 4u;
          ${R}[${C}] = ${D}(${b.getByOffset(`index${C}`)}[component${C}]);
        `;S=`
        let outputOffset = global_idx * ${d};
        var value = vec4<u32>(0);
        ${k("value",0,"u32")}
        ${k("value",1,"u32")}
        ${k("value",2,"u32")}
        ${k("value",3,"u32")}
        ${I.setByOffset("global_idx","value")}
      `}else S=`
      let outputIndices = ${I.offsetToIndices("global_idx")};
      ${z("")};
      let value = ${b.getByIndices("dataIndices")};
      ${I.setByOffset("global_idx","value")};
      `;return`
      ${y.registerUniform("outputSize","u32").registerUniform("axisDimLimit","i32").registerUniform("axis","u32").declareVariables(b,v,I)}
      ${y.mainStart()}
        ${y.guardAgainstOutOfBoundsWorkgroupSizes("uniforms.outputSize")}
        ${S}
      }`};return{name:"Gather",shaderCache:{hint:t.cacheKey,inputDependencies:["rank","rank"]},getRunData:()=>({outputs:[{dims:s,dataType:e[0].dataType}],dispatchGroup:{x:Math.ceil(c/64)},programUniforms:m}),getShaderSource:g}},oh=e=>Le({axis:e.axis}),uh=(e,t)=>{let r=e.inputs;Jd(r),e.compute(ep(e.inputs,t))}}),j_=Z(()=>{"use strict";ge(),ve(),be(),tp=(e,t,r,a,n,i,s,u,d)=>{let c=[{type:12,data:i},{type:12,data:a},{type:12,data:n},{type:12,data:r},{type:12,data:s},{type:12,data:u},{type:12,data:d}],m=[i];c.push(...ce(t.dims,m));let g=y=>{let b=G("indices_data",t.dataType,t.dims.length),v=ue("input_slice_offsets_data",12,1,1),I=[b,v],z=[{name:"output_size",type:"u32"},{name:"batch_dims",type:"u32"},{name:"input_dims",type:"u32",length:n.length},{name:"sizes_from_slice_dims_data",type:"u32",length:r.length},{name:"num_slices_per_batch",type:"u32"},{name:"input_batch_stride",type:"u32"},{name:"num_slice_dims",type:"u32"}];return`
  ${y.registerUniforms(z).declareVariables(...I)}
  ${y.mainStart()}
    ${y.guardAgainstOutOfBoundsWorkgroupSizes("uniforms.output_size")}
    let batch_idx = global_idx / uniforms.num_slices_per_batch;
    let base_offset = batch_idx * uniforms.input_batch_stride;

    let slice_indices_base_offset = global_idx * uniforms.num_slice_dims;
    var relative_slice_offset = 0;
    for (var dim_idx = 0u; dim_idx < uniforms.num_slice_dims; dim_idx ++) {
      var index = i32(indices_data[dim_idx + slice_indices_base_offset].x);
      let input_dim_idx = uniforms.batch_dims + dim_idx;
      if (index < 0) {
        ${n.length===1?"index += i32(uniforms.input_dims);":"index += i32(uniforms.input_dims[input_dim_idx]);"}
      }
      ${r.length===1?"relative_slice_offset += index * i32(uniforms.sizes_from_slice_dims_data);":"relative_slice_offset += index * i32(uniforms.sizes_from_slice_dims_data[dim_idx]);"}
    }

    input_slice_offsets_data[global_idx] =  base_offset + u32(relative_slice_offset);
  }`};return e.compute({name:"computeSliceOffsets",shaderCache:{hint:`${n.length}_${r.length}`,inputDependencies:["rank"]},getRunData:()=>({outputs:[{dims:m,dataType:e.inputs[1].dataType}],dispatchGroup:{x:Math.ceil(i/64)},programUniforms:c}),getShaderSource:g},{inputs:[t],outputs:[-1]})[0]},lh=(e,t)=>{let r=e.inputs,a=r[0].dims,n=r[0].dataType,i=r[1].dims,s=i[i.length-1],u=q.sizeToDimension(i,i.length-1),d=q.sizeFromDimension(a,t.batchDims+s),c=q.sizeToDimension(a,t.batchDims),m=q.sizeFromDimension(a,t.batchDims),g=u/c,y=new Array(s),b=d;for(let C=0;C<s;++C)y[s-1-C]=b,b*=a[t.batchDims+s-1-C];let v=tp(e,r[1],y,t.batchDims,a,u,g,m,s),I=t.batchDims+s;if(I>a.length)throw new Error("last dimension of indices must not be larger than rank of input tensor");let z=i.slice(0,-1).concat(a.slice(I)),S=q.size(z),k=[{type:12,data:S},{type:12,data:d},...ce(r[0].dims,v.dims,z)],R=C=>{let D=G("data",r[0].dataType,r[0].dims.length),M=G("slice_offsets",12,v.dims.length),N=ue("output",r[0].dataType,z.length);return`
          ${C.registerUniform("output_size","u32").registerUniform("slice_size","u32").declareVariables(D,M,N)}
            ${C.mainStart()}
            ${C.guardAgainstOutOfBoundsWorkgroupSizes("uniforms.output_size")}
          let slice_offset = slice_offsets[global_idx / uniforms.slice_size];
          output[global_idx] = data[u32(slice_offset) + global_idx % uniforms.slice_size];
        }`};e.compute({name:"GatherND",shaderCache:{hint:t.cacheKey,inputDependencies:["rank","rank"]},getRunData:()=>({outputs:[{dims:z,dataType:n}],dispatchGroup:{x:Math.ceil(S/64)},programUniforms:k}),getShaderSource:R},{inputs:[r[0],v]})},dh=e=>({batchDims:e.batch_dims,cacheKey:""})}),K_=Z(()=>{"use strict";ge(),ve(),tt(),be(),rp=(e,t)=>{if(e.length<3||e.length>4)throw new Error("GatherBlockQuantized requires 3 or 4 inputs.");let r=q.normalizeAxis(t.quantizeAxis,e[0].dims.length),a=t.blockSize,n=e[0],i=e[2],s=e.length===4?e[3]:void 0;if(i.dims.length!==n.dims.length||!n.dims.map((u,d)=>d===r?Math.ceil(u/a)===i.dims[d]:u===i.dims[d]).reduce((u,d)=>u&&d,!0))throw new Error("Scales must have the same rank as the input tensor and the dims should match except on gatherAxis.");if(s){if(s.dataType!==n.dataType)throw new Error("Zero point must have the same data type as the input tensor.");if(s.dims.length!==i.dims.length||!s.dims.map((u,d)=>u===i.dims[d]).reduce((u,d)=>u&&d,!0))throw new Error("Zero point must have the same rank as the input tensor and the dims should match except on quantizeAxis.")}},ap=(e,t)=>{let r=e[0].dims,a=e[1].dims,n=r.length,i=q.normalizeAxis(t.gatherAxis,n),s=q.normalizeAxis(t.quantizeAxis,n),u=r.slice(0);u.splice(i,1,...a);let d=q.size(u),c=e[2].dataType,m=e[0].dataType===22,g=[{type:12,data:d},{type:12,data:s},{type:12,data:i},{type:12,data:t.blockSize},...ce(...e.map((b,v)=>b.dims),u)],y=b=>{let v=G("data",e[0].dataType,e[0].dims.length),I=G("inputIndices",e[1].dataType,e[1].dims.length),z=G("scales",e[2].dataType,e[2].dims.length),S=e.length>3?G("zeroPoint",e[3].dataType,e[3].dims.length):void 0,k=ue("output",c,u.length),R=[v,I,z];S&&R.push(S);let C=[{name:"output_size",type:"u32"},{name:"quantize_axis",type:"u32"},{name:"gather_axis",type:"u32"},{name:"block_size",type:"u32"}];return`
        ${b.registerUniforms(C).declareVariables(...R,k)}
        ${b.mainStart()}
        let output_indices = ${k.offsetToIndices("global_idx")};
        var indices_indices = ${I.type.indices}(0);
        ${a.length>1?`
          for (var i: u32 = 0; i < ${a.length}; i++) {
            let index = ${k.indicesGet("output_indices","uniforms.gather_axis + i")};
            ${I.indicesSet("indices_indices","i","index")};
          }`:`indices_indices = ${k.indicesGet("output_indices","uniforms.gather_axis")};`};
        var data_indices = ${v.type.indices}(0);
        for (var i: u32 = 0; i < uniforms.gather_axis; i++) {
          let index = ${k.indicesGet("output_indices","i")};
          ${v.indicesSet("data_indices","i","index")};
        }
        var index_from_indices = ${I.getByIndices("indices_indices")};
        if (index_from_indices < 0) {
          index_from_indices += ${r[i]};
        }
        ${v.indicesSet("data_indices","uniforms.gather_axis","u32(index_from_indices)")};
        for (var i = uniforms.gather_axis + 1; i < ${u.length}; i++) {
          let index = ${k.indicesGet("output_indices",`i + ${a.length} - 1`)};
          ${v.indicesSet("data_indices","i","index")};
        }
        let data_offset = ${v.indicesToOffset("data_indices")};
        let data_index = data_offset % 8;
        // Convert 4-bit packed data to 8-bit packed data.
        let packed_4bit_quantized_data = ${v.getByOffset("data_offset / 8")};
        let packed_8bit_quantized_data = (packed_4bit_quantized_data >> (4 * (data_index % 2))) & 0x0f0f0f0f;
        let quantized_data_vec = ${m?"unpack4xI8":"unpack4xU8"}(u32(packed_8bit_quantized_data));
        let quantized_data = quantized_data_vec[data_index / 2];
        var scale_indices = data_indices;
        let quantize_axis_index = ${z.indicesGet("data_indices","uniforms.quantize_axis")} / uniforms.block_size;
        ${z.indicesSet("scale_indices","uniforms.quantize_axis","quantize_axis_index")};
        var scale = ${z.getByIndices("scale_indices")};
        ${S?`
              let zero_point_indices = scale_indices;
              let zero_point_offset = ${S.indicesToOffset("zero_point_indices")};
              let zero_point_index = zero_point_offset % 8;
              let packed_4bit_zero_points = ${S.getByOffset("zero_point_offset / 8")};
              let packed_8bit_zero_points = (packed_4bit_zero_points >> (4 * (zero_point_index % 2))) & 0x0f0f0f0f;
              let zero_point_vec = ${m?"unpack4xI8":"unpack4xU8"}(u32(packed_8bit_zero_points));
              let zero_point = zero_point_vec[zero_point_index / 2];`:"var zero_point = 0"};
        let dequantized_data = ${it(c)}(quantized_data - zero_point) * scale;
        ${k.setByOffset("global_idx","dequantized_data")};
    }`};return{name:"GatherBlockQuantized",shaderCache:{hint:`${t.cacheKey};${e.filter((b,v)=>v!==1).map(b=>b.dims.join("_")).join(";")}`,inputDependencies:Array.from({length:e.length},(b,v)=>"rank")},getRunData:()=>({outputs:[{dims:u,dataType:c}],dispatchGroup:{x:Math.ceil(d/64)},programUniforms:g}),getShaderSource:y}},ph=(e,t)=>{let r=e.inputs;rp(r,t),e.compute(ap(e.inputs,t))},ch=e=>Le({blockSize:e.blockSize,gatherAxis:e.gatherAxis,quantizeAxis:e.quantizeAxis})}),Z_=Z(()=>{"use strict";ge(),ve(),tt(),be(),np=e=>{if(!e||e.length!==2)throw new Error("GatherElements requires 2 inputs.");if(e[0].dims.length<1)throw new Error("GatherElements requires that the data input be rank >= 1.");if(e[0].dims.length!==e[1].dims.length)throw new Error(`GatherElements requires that the data input and
                     indices input tensors be of same rank.`)},ip=(e,t)=>{let r=e[0].dims,a=e[0].dataType,n=r.length,i=e[1].dims,s=e[1].dataType,u=q.normalizeAxis(t.axis,n),d=r[u],c=i.slice(0),m=q.size(c),g=G("input",a,n),y=G("indicesInput",s,i.length),b=ue("output",a,c.length),v=[{type:12,data:m},{type:6,data:d},{type:12,data:u}];return v.push(...ce(r,i,c)),{name:"GatherElements",shaderCache:{inputDependencies:["rank","rank"]},getRunData:()=>({outputs:[{dims:c,dataType:e[0].dataType}],dispatchGroup:{x:Math.ceil(m/64)},programUniforms:v}),getShaderSource:I=>`
      ${I.registerUniform("outputSize","u32").registerUniform("axisDimLimit","i32").registerUniform("axis","u32").declareVariables(g,y,b)}
      ${I.mainStart()}
      ${I.guardAgainstOutOfBoundsWorkgroupSizes("uniforms.outputSize")}

      let outputIndices = ${b.offsetToIndices("global_idx")};

      var idx = ${y.getByOffset("global_idx")};
      if (idx < 0) {
        idx = idx + uniforms.axisDimLimit;
      }
      var inputIndices = ${g.type.indices}(outputIndices);
      ${g.indicesSet("inputIndices","uniforms.axis","u32(idx)")};
      let value = ${g.getByIndices("inputIndices")};

      ${b.setByOffset("global_idx","value")};
  }`}},fh=e=>Le({axis:e.axis}),mh=(e,t)=>{let r=e.inputs;np(r),e.compute(ip(e.inputs,t))}}),Y_=Z(()=>{"use strict";ge(),ve(),be(),sp=e=>{if(!e)throw new Error("Input is missing");if(e.length<2||e.length>3)throw new Error("Invaid input number.");if(e.length===3&&e[2].dims.length>2)throw new Error("Invalid input shape of C");if(e[0].dataType!==e[1].dataType||e.length===3&&e[0].dataType!==e[2].dataType)throw new Error("Input types are mismatched")},op=(e,t)=>{let r=e[0].dims.slice(),a=e[1].dims.slice(),[n,i,s]=df.getShapeOfGemmResult(r,t.transA,a,t.transB,e.length===3?e[2].dims:void 0),u=[n,i];if(!u)throw new Error("Can't use gemm on the given tensors");let d=16,c=Math.ceil(i/d),m=Math.ceil(n/d),g=!0,y=q.size(u),b=[{type:12,data:g?c:y},{type:12,data:n},{type:12,data:i},{type:12,data:s},{type:1,data:t.alpha},{type:1,data:t.beta}],v=["type","type"];e.length===3&&(b.push(...ce(e[2].dims)),v.push("rank")),b.push(...ce(u));let I=S=>{let k="";t.transA&&t.transB?k="value += a[k * uniforms.M + m] * b[n * uniforms.K + k];":t.transA&&!t.transB?k="value += a[k * uniforms.M + m] * b[k * uniforms.N + n];":!t.transA&&t.transB?k="value += a[m * uniforms.K + k] * b[n * uniforms.K + k];":!t.transA&&!t.transB&&(k="value += a[m * uniforms.K + k] * b[k * uniforms.N + n];");let R=t.alpha===1?"":"value *= uniforms.alpha;",C=G("a",e[0].dataType,e[0].dims),D=G("b",e[1].dataType,e[1].dims),M=C.type.value,N=null,T=[C,D];e.length===3&&(N=G("c",e[2].dataType,e[2].dims.length),T.push(N));let K=ue("output",e[0].dataType,u.length);T.push(K);let X=[{name:"output_size",type:"u32"},{name:"M",type:"u32"},{name:"N",type:"u32"},{name:"K",type:"u32"},{name:"alpha",type:"f32"},{name:"beta",type:"f32"}];return`
  ${S.registerUniforms(X).declareVariables(...T)}

  ${S.mainStart()}
    ${S.guardAgainstOutOfBoundsWorkgroupSizes("uniforms.output_size")}

    let m = global_idx / uniforms.N;
    let n = global_idx % uniforms.N;

    var value = ${M}(0);
    for (var k: u32 = 0u; k < uniforms.K; k++) {
      ${k}
    }

    ${R}
    ${N!=null?`let cOffset = ${N.broadcastedIndicesToOffset("vec2(m, n)",K)}; value += ${M}(uniforms.beta) * ${N.getByOffset("cOffset")};`:""}
    output[global_idx] = value;
  }`},z=S=>{let k=G("a",e[0].dataType,e[0].dims),R=G("b",e[1].dataType,e[1].dims),C=null,D=[k,R];e.length===3&&(C=G("c",e[2].dataType,e[2].dims.length),D.push(C));let M=ue("output",e[0].dataType,u.length);D.push(M);let N=[{name:"num_tile_n",type:"u32"},{name:"M",type:"u32"},{name:"N",type:"u32"},{name:"K",type:"u32"},{name:"alpha",type:"f32"},{name:"beta",type:"f32"}],T="",K="";t.transA&&t.transB?(K=`
      var col = tile_row_start + local_id.x;
      var row = k_start + local_id.y;
      if (col < uniforms.M && row < uniforms.K) {
        tile_a[local_id.y][local_id.x] = a[row * uniforms.M + col];
      } else {
        tile_a[local_id.y][local_id.x] = ${k.type.value}(0);
      }

      col = k_start + local_id.x;
      row = tile_col_start + local_id.y;
      if (col < uniforms.K && row < uniforms.N) {
        tile_b[local_id.y][local_id.x] = b[row * uniforms.K + col];
      } else {
        tile_b[local_id.y][local_id.x] = ${R.type.value}(0);
      }
      `,T="value += tile_a[k][local_id.y] * tile_b[local_id.x][k];"):t.transA&&!t.transB?(K=`
      var col = tile_row_start + local_id.x;
      var row = k_start + local_id.y;
      if (col < uniforms.M && row < uniforms.K) {
        tile_a[local_id.y][local_id.x] = a[row * uniforms.M + col];
      } else {
        tile_a[local_id.y][local_id.x] = ${k.type.value}(0);
      }

      col = tile_col_start + local_id.x;
      row = k_start + local_id.y;
      if (col < uniforms.N && row < uniforms.K) {
        tile_b[local_id.y][local_id.x] = b[row * uniforms.N + col];
      } else {
        tile_b[local_id.y][local_id.x] = ${R.type.value}(0);
      }
      `,T="value += tile_a[k][local_id.y] * tile_b[k][local_id.x];"):!t.transA&&t.transB?(K=`
      var col = k_start + local_id.x;
      var row = tile_row_start + local_id.y;
      if (col < uniforms.K && row < uniforms.M) {
        tile_a[local_id.y][local_id.x] = a[row * uniforms.K + col];
      } else {
        tile_a[local_id.y][local_id.x] = ${k.type.value}(0);
      }

      col = k_start + local_id.x;
      row = tile_col_start + local_id.y;
      if (col < uniforms.K && row < uniforms.N) {
        tile_b[local_id.y][local_id.x] = b[row * uniforms.K + col];
      } else {
        tile_b[local_id.y][local_id.x] = ${R.type.value}(0);
      }
      `,T="value += tile_a[local_id.y][k] * tile_b[local_id.x][k];"):!t.transA&&!t.transB&&(K=`
      var col = k_start + local_id.x;
      var row = tile_row_start + local_id.y;
      if (col < uniforms.K && row < uniforms.M) {
        tile_a[local_id.y][local_id.x] = a[row * uniforms.K + col];
      } else {
        tile_a[local_id.y][local_id.x] = ${k.type.value}(0);
      }

      col = tile_col_start + local_id.x;
      row = k_start + local_id.y;
      if (col < uniforms.N && row < uniforms.K) {
        tile_b[local_id.y][local_id.x] = b[row * uniforms.N + col];
      } else {
        tile_b[local_id.y][local_id.x] = ${R.type.value}(0);
      }
      `,T="value += tile_a[local_id.y][k] * tile_b[k][local_id.x];");let X=t.alpha===1?"":"value *= uniforms.alpha;";return`
  ${S.registerUniforms(N).declareVariables(...D)}
  var<workgroup> tile_a: array<array<${k.type.storage}, ${d}>, ${d}>;
  var<workgroup> tile_b: array<array<${R.type.storage}, ${d}>, ${d}>;
  ${S.mainStart([d,d,1])}
    let tile_col_start = (workgroup_index % uniforms.num_tile_n) * ${d};
    let tile_row_start = (workgroup_index / uniforms.num_tile_n) * ${d};
    let num_tiles = (uniforms.K - 1) / ${d} + 1;
    var k_start = 0u;
    var value = ${M.type.value}(0);
    for (var t: u32 = 0u; t < num_tiles; t++) {
      ${K}
      k_start = k_start + ${d};
      workgroupBarrier();

      for (var k: u32 = 0u; k < ${d}; k++) {
        ${T}
      }
      workgroupBarrier();
    }

    ${X}
    let m = tile_row_start + local_id.y;
    let n = tile_col_start + local_id.x;
    ${C!=null?`let cOffset = ${C.broadcastedIndicesToOffset("vec2(m, n)",M)}; value += ${M.type.value}(uniforms.beta) * ${C.getByOffset("cOffset")};`:""}
    if (m < uniforms.M && n < uniforms.N) {
      output[m * uniforms.N + n] = value;
    }
  }`};return g?{name:"GemmShared",shaderCache:{hint:`${t.cacheKey}`,inputDependencies:v},getRunData:()=>({outputs:[{dims:u,dataType:e[0].dataType}],dispatchGroup:{x:c*m},programUniforms:b}),getShaderSource:z}:{name:"Gemm",shaderCache:{hint:`${t.cacheKey}`,inputDependencies:v},getRunData:()=>({outputs:[{dims:u,dataType:e[0].dataType}],dispatchGroup:{x:Math.ceil(y/64)},programUniforms:b}),getShaderSource:I}},hh=e=>{let t=e.transA,r=e.transB,a=e.alpha,n=e.beta;return{transA:t,transB:r,alpha:a,beta:n,cacheKey:`${e.transA};${e.transB};${e.alpha===1}`}},gh=(e,t)=>{sp(e.inputs),e.compute(op(e.inputs,t))}}),X_=Z(()=>{"use strict";ge(),ve(),tt(),be(),[Kt,er,Tr,Ir]=[0,1,2,3],up=e=>{if(e[0].dims.length!==4)throw new Error("only 4-D tensor is supported.");if(e[0].dims.length!==e[1].dims.length)throw new Error("input dimensions must be equal to grid dimensions");if(e[0].dims.length-2!==e[1].dims[e[1].dims.length-1])throw new Error(`last dimension of grid must be equal to ${e[0].dims.length-2}`);if(e[0].dims[0]!==e[1].dims[0])throw new Error("grid batch size must match input batch size")},lp=`
  fn gs_get_cubic_coeffs(x: f32) -> vec4<f32> {
    let cubic_alpha = -0.75f;
    let x_abs = abs(x);
    var coeffs: vec4<f32>;
    coeffs[0] = (((cubic_alpha * (x_abs + 1) - 5 * cubic_alpha) * (x_abs + 1) + 8 * cubic_alpha) * (x_abs + 1) - 4 * cubic_alpha);
    coeffs[1] = (((cubic_alpha + 2) * x_abs - (cubic_alpha + 3)) * x_abs * x_abs + 1);
    coeffs[2] = (((cubic_alpha + 2) * (1 - x_abs) - (cubic_alpha + 3)) * (1 - x_abs) * (1 - x_abs) + 1);
    coeffs[3] = (((cubic_alpha * (2 - x_abs) - 5 * cubic_alpha) * (2 - x_abs) + 8 * cubic_alpha) * (2 - x_abs) - 4 * cubic_alpha);
    return coeffs;
  }
`,dp=e=>`
  fn gs_bicubic_interpolate(p: mat4x4<${e}>, x: f32, y: f32) -> ${e} {
    var v: vec4<f32>;
    var coeffs = gs_get_cubic_coeffs(x);
    for (var i = 0; i < 4; i++) {
      v[i] = coeffs[0] * p[i][0] + coeffs[1] * p[i][1] + coeffs[2] * p[i][2] + coeffs[3] * p[i][3];
    }
    coeffs = gs_get_cubic_coeffs(y);
    let pixel = ${e}(coeffs[0] * v[0] + coeffs[1] * v[1] + coeffs[2] * v[2] + coeffs[3] * v[3]);
    return pixel;
  }
`,pp=e=>`
  fn gs_denormalize(n: f32, length: i32) -> f32 {
    ${e.alignCorners===0?`
    // alignCorners: false => [-1, 1] to [-0.5, length - 0.5]
    return ((n + 1.0) * f32(length) - 1.0) / 2.0;
    `:`
    // alignCorners: true => [-1, 1] to [0, length - 1]
    return (n + 1.0) / 2.0 * (f32(length - 1));
    `}
  }
`,cp=e=>`
  ${e.paddingMode==="reflection"?`
      fn gs_reflect(x: i32, x_min: f32, x_max: f32) -> u32 {
        var dx = 0.0;
        var fx = f32(x);
        let range = x_max - x_min;
        if (fx < x_min) {
          dx = x_min - fx;
          let n = u32(dx / range);
          let r = dx - f32(n) * range;
          if (n % 2 == 0) {
            fx = x_min + r;
          } else {
            fx = x_max - r;
          }
        } else if (fx > x_max) {
          dx = fx - x_max;
          let n = u32(dx / range);
          let r = dx - f32(n) * range;
          if (n % 2 == 0) {
            fx = x_max - r;
          } else {
            fx = x_min + r;
          }
        }
        return u32(fx);
      }`:""}
`,fp=(e,t,r)=>`
  fn pixel_at_grid(r: i32, c: i32, H: i32, W: i32, batch: u32, channel: u32, border: vec4<f32>) -> ${t} {
     var pixel = ${t}(0);
     var indices = vec4<u32>(0);
     indices[${Kt}] = batch;
     indices[${er}] = channel;`+(()=>{switch(r.paddingMode){case"zeros":return`
          if (r >= 0 && r < H && c >=0 && c < W) {
            indices[${Tr}] = u32(r);
            indices[${Ir}] = u32(c);
          } else {
            return ${t}(0);
          }
        `;case"border":return`
          indices[${Tr}] = u32(clamp(r, 0, H - 1));
          indices[${Ir}] = u32(clamp(c, 0, W - 1));
        `;case"reflection":return`
          indices[${Tr}] = gs_reflect(r, border[1], border[3]);
          indices[${Ir}] = gs_reflect(c, border[0], border[2]);
        `;default:throw new Error(`padding mode ${r.paddingMode} is not supported`)}})()+`
    return ${e.getByIndices("indices")};
  }
`,mp=(e,t,r)=>(()=>{switch(r.mode){case"nearest":return`
          let result = pixel_at_grid(i32(round(y)), i32(round(x)), H_in, W_in, indices[${Kt}], indices[${er}], border);
        `;case"bilinear":return`
          let x1 = i32(floor(x));
          let y1 = i32(floor(y));
          let x2 = x1 + 1;
          let y2 = y1 + 1;

          let p11 = pixel_at_grid(y1, x1, H_in, W_in, indices[${Kt}], indices[${er}], border);
          let p12 = pixel_at_grid(y1, x2, H_in, W_in, indices[${Kt}], indices[${er}], border);
          let p21 = pixel_at_grid(y2, x1, H_in, W_in, indices[${Kt}], indices[${er}], border);
          let p22 = pixel_at_grid(y2, x2, H_in, W_in, indices[${Kt}], indices[${er}], border);

          let dx2 = ${t}(f32(x2) - x);
          let dx1 = ${t}(x - f32(x1));
          let dy2 = ${t}(f32(y2) - y);
          let dy1 = ${t}(y - f32(y1));
          let result = dy2 * (dx2 * p11 + dx1 * p12) + dy1 * (dx2 * p21 + dx1 * p22);
        `;case"bicubic":return`
          let x0 = i32(floor(x)) - 1;
          let y0 = i32(floor(y)) - 1;
          var p: mat4x4<${t}>;
          for (var h = 0; h < 4; h++) {
            for (var w = 0; w < 4; w++) {
              p[h][w] = pixel_at_grid(h + y0, w + x0, H_in, W_in, indices[${Kt}], indices[${er}], border);
            }
          }

          let dx = x - f32(x0 + 1);
          let dy = y - f32(y0 + 1);
          let result = gs_bicubic_interpolate(p, dx, dy);
        `;default:throw new Error(`mode ${r.mode} is not supported`)}})()+`${e.setByOffset("global_idx","result")}`,hp=(e,t)=>{let r=G("x",e[0].dataType,e[0].dims.length),a=[e[1].dims[0],e[1].dims[1],e[1].dims[2]],n=G("grid",e[1].dataType,a.length,2),i=[e[0].dims[0],e[0].dims[1],e[1].dims[1],e[1].dims[2]];t.format==="NHWC"&&(i=[e[0].dims[0],e[1].dims[1],e[1].dims[2],e[0].dims[3]],[Kt,er,Tr,Ir]=[0,3,1,2]);let s=ue("output",e[0].dataType,i.length),u=r.type.value,d=q.size(i),c=[{type:12,data:d},...ce(e[0].dims,a,i)],m=g=>`
  ${g.registerUniform("output_size","u32").declareVariables(r,n,s)}
  ${lp}
  ${dp(u)}
  ${pp(t)}
  ${cp(t)}
  ${fp(r,u,t)}

  ${g.mainStart()}
    ${g.guardAgainstOutOfBoundsWorkgroupSizes("uniforms.output_size")}
      let H_in = i32(uniforms.x_shape[${Tr}]);
      let W_in = i32(uniforms.x_shape[${Ir}]);

      ${t.alignCorners===0?`
      let x_min = -0.5;
      let x_max = f32(W_in) - 0.5;
      let y_min = -0.5;
      let y_max = f32(H_in) - 0.5;
      `:`
      let x_min = 0.0;
      let x_max = f32(W_in) - 1.0;
      let y_min = 0.0;
      let y_max = f32(H_in) - 1.0;
      `};
      let border = vec4<f32>(x_min, y_min, x_max, y_max);

      let indices = ${s.offsetToIndices("global_idx")};
      var grid_indices = vec3<u32>(indices[${Kt}], indices[${Tr}], indices[${Ir}]);
      let nxy = ${n.getByIndices("grid_indices")};
      var x = gs_denormalize(f32(nxy[0]), W_in);
      var y = gs_denormalize(f32(nxy[1]), H_in);

      ${mp(s,u,t)}
  }`;return{name:"GridSample",shaderCache:{hint:`${t.cacheKey}`,inputDependencies:["type","type"]},getRunData:g=>{let y=q.size(i);return{outputs:[{dims:i,dataType:g[0].dataType}],dispatchGroup:{x:Math.ceil(y/64)},programUniforms:c}},getShaderSource:m}},_h=(e,t)=>{up(e.inputs),e.compute(hp(e.inputs,t))},yh=e=>Le({alignCorners:e.align_corners,mode:e.mode,paddingMode:e.padding_mode,format:e.format})}),bh=Z(()=>{"use strict";ge(),ve(),tt(),to(),no(),be(),gr(),dt=(e,t)=>e.length>t&&e[t].dims.length>0?e[t]:void 0,gp=(e,t)=>{let r=e[0],a=dt(e,1),n=dt(e,2),i=dt(e,3),s=dt(e,4),u=dt(e,5),d=dt(e,6),c=dt(e,7);if(r.dims.length!==3&&r.dims.length!==5)throw new Error("Input query is expected to have 3 or 5 dimensions");let m=r.dims[0],g=r.dims[1],y=r.dims.length===3?r.dims[2]:t.numHeads*r.dims[4],b=g,v=0,I=0,z=Math.floor(y/t.numHeads);if(d&&c&&q.size(d.dims)&&q.size(c.dims)){if(d.dims.length!==4)throw new Error('Input "past_key" is expected to have 4 dimensions');if(d.dims[0]!==m||d.dims[1]!==t.numHeads||d.dims[3]!==z)throw new Error('Input "past_key" shape (batch_size, num_heads, past_sequence_length, head_size)');if(c.dims[0]!==m||c.dims[1]!==t.numHeads||c.dims[3]!==z)throw new Error('Input "past_value" shape (batch_size, num_heads, past_sequence_length, head_size)');if(d.dims[2]!==c.dims[2])throw new Error('Input "past_key" and "past_value" shall have same dim 2 (past_sequence_length)');if(c.dims.length!==4)throw new Error('Input "past_value" is expected to have 4 dimensions');v=d.dims[2],I=d.dims[2]}else if(d&&q.size(d.dims)||c&&q.size(c.dims))throw new Error('Input "past_key" and "past_value" shall be both present or both absent');let S;if(a&&q.size(a.dims)>0){if(r.dims.length!==3)throw new Error('Input "query" is expected to have 3 dimensions when key is given');if(a.dims.length<3||a.dims.length>5)throw new Error('Input "key" is expected to have 3, 4, or 5 dimensions');if(r.dims[0]!==a.dims[0])throw new Error('Input "query" and "key" shall have same dim 0 (batch size)');if(a.dims.length===3){if(a.dims[2]!==r.dims[2])throw new Error('Input "query" and "key" shall have same dim 2 (hidden_size)');S=2,b=a.dims[1]}else if(a.dims.length===5){if(a.dims[2]!==t.numHeads||a.dims[3]!==2||a.dims[4]!==z)throw new Error('Expect "key" shape (batch_size, kv_sequence_length, num_heads, 2, head_size) for packed kv');if(n)throw new Error('Expect "value" be none when "key" has packed kv format.');S=5,b=a.dims[1]}else{if(a.dims[1]!==t.numHeads||a.dims[3]!==z)throw new Error('Expect "key" shape (batch_size, num_heads, kv_sequence_length, head_size) for past_key');S=0,b=a.dims[2]}}else{if(r.dims.length!==5)throw new Error('Input "query" is expected to have 5 dimensions when key is empty');if(r.dims[2]!==t.numHeads||r.dims[3]!==3)throw new Error('Expect "query" shape (batch_size, kv_sequence_length, num_heads, 3, head_size) for packed kv');S=3}if(i&&q.size(i.dims)>0){if(i.dims.length!==1)throw new Error('Input "bias" is expected to have 1 dimension');if(a&&a.dims.length===5&&a.dims[3]===2)throw new Error("bias is not allowed for packed kv.")}let k=v+b,R=0;if(s&&q.size(s.dims)>0){R=8;let N=s.dims;throw N.length===1?N[0]===m?R=1:N[0]===3*m+2&&(R=3):N.length===2&&N[0]===m&&N[1]===k&&(R=5),R===8?new Error('Input "key_padding_mask" shape shall be (batch_size) or (batch_size, total_sequence_length)'):new Error("Mask not supported")}let C=!1,D=y;if(n&&q.size(n.dims)>0){if(n.dims.length!==3&&n.dims.length!==4)throw new Error('Input "value" is expected to have 3 or 4 dimensions');if(r.dims[0]!==n.dims[0])throw new Error('Input "query" and "value" shall have same dim 0 (batch_size)');if(n.dims.length===3){if(b!==n.dims[1])throw new Error('Input "key" and "value" shall have the same dim 1 (kv_sequence_length)');D=n.dims[2]}else{if(b!==n.dims[2])throw new Error('Input "key" and "value" shall have the same dim 2 (kv_sequence_length)');D=n.dims[1]*n.dims[3],C=!0}}let M=!1;if(s&&q.size(s.dims)>0)throw new Error("Key padding mask is not supported");if(u&&q.size(u.dims)>0){if(u.dims.length!==4)throw new Error('Input "attention_bias" is expected to have 4 dimensions');if(u.dims[0]!==m||u.dims[1]!==t.numHeads||u.dims[2]!==g||u.dims[3]!==k)throw new Error('Expect "attention_bias" shape (batch_size, num_heads, sequence_length, total_sequence_length)')}return{batchSize:m,sequenceLength:g,pastSequenceLength:v,kvSequenceLength:b,totalSequenceLength:k,maxSequenceLength:I,inputHiddenSize:0,hiddenSize:y,vHiddenSize:D,headSize:z,vHeadSize:Math.floor(D/t.numHeads),numHeads:t.numHeads,isUnidirectional:!1,pastPresentShareBuffer:!1,maskFilterValue:t.maskFilterValue,maskType:R,scale:t.scale,broadcastResPosBias:M,passPastInKv:C,qkvFormat:S}},wh=e=>Le({...e}),is=Le({perm:[0,2,1,3]}),_p=(e,t,r,a,n,i,s)=>{let u=[a,n,i],d=q.size(u),c=[{type:12,data:d},{type:12,data:s},{type:12,data:i}],m=g=>{let y=ue("qkv_with_bias",t.dataType,u),b=G("qkv",t.dataType,u),v=G("bias",r.dataType,u),I=[{name:"output_size",type:"u32"},{name:"bias_offset",type:"u32"},{name:"hidden_size",type:"u32"}];return`
  ${g.registerUniforms(I).declareVariables(b,v,y)}
  ${g.mainStart()}
    ${g.guardAgainstOutOfBoundsWorkgroupSizes("uniforms.output_size")}
    let bias_offset_idx = (global_idx % uniforms.hidden_size) + uniforms.bias_offset;

    qkv_with_bias[global_idx] = qkv[global_idx] + bias[bias_offset_idx];
  }`};return e.compute({name:"MultiHeadAttentionAddBias",shaderCache:{inputDependencies:["type","type"]},getRunData:()=>({outputs:[{dims:u,dataType:t.dataType,gpuDataType:0}],dispatchGroup:{x:Math.ceil(d/64)},programUniforms:c}),getShaderSource:m},{inputs:[t,r],outputs:[-1]})[0]},Ba=(e,t,r,a,n,i,s,u)=>{let d=i;if(s&&q.size(s.dims)>0){if(a===1)throw new Error("AddBiasReshape is not implemented. Please export your model with packed QKV or KV");return d=_p(e,i,s,t,a,r*n,u),d=d.reshape([t,a,r,n]),r===1||a===1?d:e.compute(bt(d,is.perm),{inputs:[d],outputs:[-1]})[0]}else return i.dims.length===3&&(d=i.reshape([t,a,r,n])),r===1||a===1?d:e.compute(bt(d,is.perm),{inputs:[d],outputs:[-1]})[0]},vh=(e,t)=>{let r=gp(e.inputs,t),a=e.inputs[0],n=dt(e.inputs,1),i=dt(e.inputs,2),s=dt(e.inputs,3),u=dt(e.inputs,4),d=dt(e.inputs,5),c=dt(e.inputs,6),m=dt(e.inputs,7);if(a.dims.length===5)throw new Error("Packed QKV is not implemented");if(n?.dims.length===5)throw new Error("Packed KV is not implemented");let g=n&&i&&n.dims.length===4&&i.dims.length===4,y=Ba(e,r.batchSize,r.numHeads,r.sequenceLength,r.headSize,a,s,0);if(g)return Ua(e,y,n,i,u,void 0,c,m,d,r);if(!n||!i)throw new Error("key and value must be provided");let b=Ba(e,r.batchSize,r.numHeads,r.kvSequenceLength,r.headSize,n,s,r.hiddenSize),v=Ba(e,r.batchSize,r.numHeads,r.kvSequenceLength,r.vHeadSize,i,s,2*r.hiddenSize);Ua(e,y,b,v,u,void 0,c,m,d,r)}}),kh=Z(()=>{"use strict";ge(),ve(),tt(),be(),yp=e=>{if(!e||e.length<1)throw new Error("too few inputs")},wp=(e,t)=>{let r=[],a=t.numOutputs;return e[1].dims[0]>0&&(e[1].getBigInt64Array().forEach(n=>r.push(Number(n))),a=r.length),Le({numOutputs:a,axis:t.axis,splitSizes:r})},vp=e=>`
fn calculateOutputIndex(index: u32) -> u32 {
    for (var i: u32 = 0u; i < ${e}u; i += 1u ) {
    if (index < ${de("uniforms.size_in_split_axis","i",e)}) {
        return i;
    }
    }
    return ${e}u;
}`,bp=e=>{let t=e.length,r=[];for(let a=0;a<t;++a){let n=e[a].setByIndices("indices","input[global_idx]");t===1?r.push(n):a===0?r.push(`if (output_number == ${a}u) { ${n} }`):a===t-1?r.push(`else { ${n} }`):r.push(`else if (output_number == ${a}) { ${n} }`)}return`
      fn writeBufferData(output_number: u32, indices: ${e[0].type.indices}, global_idx: u32) {
        ${r.join(`
`)}
      }`},Ms=(e,t)=>{let r=e[0].dims,a=q.size(r),n=e[0].dataType,i=q.normalizeAxis(t.axis,r.length),s=new Array(t.numOutputs),u=G("input",n,r.length),d=new Array(t.numOutputs),c=[],m=[],g=0,y=[{type:12,data:a}];for(let v=0;v<t.numOutputs;v++){g+=t.splitSizes[v],d[v]=g;let I=r.slice();I[i]=t.splitSizes[v],m.push(I),s[v]=ue(`output${v}`,n,I.length),c.push({dims:m[v],dataType:e[0].dataType})}y.push({type:12,data:d},...ce(r,...m));let b=v=>`
  ${v.registerUniform("input_size","u32").registerUniform("size_in_split_axis","u32",d.length).declareVariables(u,...s)}
  ${vp(d.length)}
  ${bp(s)}

  ${v.mainStart()}
    ${v.guardAgainstOutOfBoundsWorkgroupSizes("uniforms.input_size")}

    var indices = ${u.offsetToIndices("global_idx")};
    var index = ${u.indicesGet("indices",i)};
    let output_number = calculateOutputIndex(index);
    if (output_number != 0) {
      index -= ${de("uniforms.size_in_split_axis","output_number - 1u",d.length)};
      ${u.indicesSet("indices",i,"index")};
    }
    writeBufferData(output_number, indices, global_idx);
  }`;return{name:"Split",shaderCache:{hint:t.cacheKey,inputDependencies:["rank"]},getShaderSource:b,getRunData:()=>({outputs:c,dispatchGroup:{x:Math.ceil(a/64)},programUniforms:y})}},$h=(e,t)=>{yp(e.inputs);let r=e.inputs.length===1?t:wp(e.inputs,t);e.compute(Ms(e.inputs,r),{inputs:[0]})},xh=e=>{let t=e.axis,r=e.splitSizes,a=e.numOutputs<0?r.length:e.numOutputs;if(a!==r.length)throw new Error("numOutputs and splitSizes length must be equal");return Le({axis:t,numOutputs:a,splitSizes:r})}}),Eh=Z(()=>{"use strict";ge(),ve(),tt(),be(),$p=(e,t)=>{let[r,a,n,i]=e,{numHeads:s,rotaryEmbeddingDim:u}=t;if(r.dims.length!==3&&r.dims.length!==4)throw new Error(`Input 'x' is expected to have 3 or 4 dimensions, got ${r.dims.length}`);if(!q.areEqual(a.dims,[])&&!q.areEqual(a.dims,[1])&&a.dims.length!==2)throw new Error(`Input 'position_ids' is expected to have 0, 1, or 2 dimensions, got ${a.dims.length}`);if(n.dims.length!==2)throw new Error(`Input 'cos_cache' is expected to have 2 dimensions, got ${n.dims.length}`);if(i.dims.length!==2)throw new Error(`Input 'sin_cache' is expected to have 2 dimensions, got ${i.dims.length}`);if(!q.areEqual(n.dims,i.dims))throw new Error("Inputs 'cos_cache' and 'sin_cache' are expected to have the same shape");if(u>0&&s===0)throw new Error("num_heads must be provided if rotary_embedding_dim is specified");let d=r.dims[0],c=r.dims[r.dims.length-2],m=n.dims[0],g=q.sizeFromDimension(r.dims,1)/c,y=u===0?n.dims[1]*2:g/s;if(u>y)throw new Error("rotary_embedding_dim must be less than or equal to head_size");if(a.dims.length===2){if(d!==a.dims[0])throw new Error(`Input 'position_ids' dimension 0 should be of size batch_size, got ${a.dims[0]}`);if(c!==a.dims[1])throw new Error(`Input 'position_ids' dimension 1 should be of size sequence_length, got ${a.dims[1]}`)}if(c>m)throw new Error("Updating cos_cache and sin_cache in RotaryEmbedding is not currently supported");if(y/2!==n.dims[1]&&u/2!==n.dims[1])throw new Error(`Input 'cos_cache' dimension 1 should be same as head_size / 2 or rotary_embedding_dim / 2, got ${n.dims[1]}`)},Nn=(e,t)=>{let{interleaved:r,numHeads:a,rotaryEmbeddingDim:n,scale:i}=t,s=e[0].dims[0],u=q.sizeFromDimension(e[0].dims,1),d=e[0].dims[e[0].dims.length-2],c=u/d,m=e[2].dims[1],g=n===0?m*2:c/a,y=new Array(s,d,c/g,g-m),b=q.computeStrides(y),v=[{type:1,data:i},{type:12,data:y},{type:12,data:b},...e[0].dims.length===3?new Array({type:12,data:[u,c,g,1]}):[],...e[0].dims.length===4?new Array({type:12,data:[u,g,d*g,1]}):[],...ce(e[0].dims,e[1].dims,e[2].dims,e[3].dims,e[0].dims)],I=z=>{let S=G("input",e[0].dataType,e[0].dims.length),k=G("position_ids",e[1].dataType,e[1].dims.length),R=G("cos_cache",e[2].dataType,e[2].dims.length),C=G("sin_cache",e[3].dataType,e[3].dims.length),D=ue("output",e[0].dataType,e[0].dims.length);return z.registerUniforms([{name:"scale",type:"f32"},{name:"global_shape",type:"u32",length:y.length},{name:"global_strides",type:"u32",length:b.length},{name:"input_output_strides",type:"u32",length:b.length}]),`
        ${z.declareVariables(S,k,R,C,D)}

        ${z.mainStart(ta)}
          let half_rotary_emb_dim = uniforms.${R.name}_shape[1];
          let bsnh = global_idx / uniforms.global_strides % uniforms.global_shape;
          let size = uniforms.global_shape[0] * uniforms.global_strides[0];
          ${z.guardAgainstOutOfBoundsWorkgroupSizes("size")}

          if (bsnh[3] < half_rotary_emb_dim) {
            let position_ids_idx =
                ${k.broadcastedIndicesToOffset("bsnh.xy",ue("",k.type.tensor,2))};
            let position_id =
                u32(${k.getByOffset("position_ids_idx")}) + select(0, bsnh[1], position_ids_idx == 0);
            let i = dot(bsnh, uniforms.input_output_strides) + select(0, bsnh[3], ${r});
            let j = i + select(half_rotary_emb_dim, 1, ${r});
            let re = ${S.getByOffset("i")} * ${R.get("position_id","bsnh[3]")} -
                ${S.getByOffset("j")} * ${C.get("position_id","bsnh[3]")};
            ${D.setByOffset("i","re")}
            let im = ${S.getByOffset("i")} * ${C.get("position_id","bsnh[3]")} +
                ${S.getByOffset("j")} * ${R.get("position_id","bsnh[3]")};
            ${D.setByOffset("j","im")}
          } else {
            let k = dot(bsnh, uniforms.input_output_strides) + half_rotary_emb_dim;
            ${D.setByOffset("k",S.getByOffset("k"))}
          }
        }`};return{name:"RotaryEmbedding",shaderCache:{hint:Le({interleaved:r}).cacheKey,inputDependencies:["rank","rank","rank","rank"]},getShaderSource:I,getRunData:()=>({outputs:[{dims:e[0].dims,dataType:e[0].dataType}],dispatchGroup:{x:Math.ceil(q.size(y)/ta)},programUniforms:v})}},Sh=(e,t)=>{$p(e.inputs,t),e.compute(Nn(e.inputs,t))}}),Q_=Z(()=>{"use strict";tt(),ge(),no(),bh(),kh(),gr(),Eh(),be(),xp=(e,t)=>{if(t.doRotary&&e.length<=7)throw new Error("cos_cache and sin_cache inputs are required if do_rotary is specified");let r=e[0],a=e[1],n=e[2],i=e[3],s=e[4];if(t.doRotary!==0&&e.length<=7)throw new Error("cos_cast and sin_cache are expected if do_rotary attribute is non-zero");if(t.localWindowSize!==-1)throw new Error("Local attention is not supported");if(t.softcap!==0)throw new Error("Softcap is not supported");if(t.rotaryInterleaved!==0)throw new Error("Rotary interleaved is not supported");if(t.smoothSoftmax)throw new Error("Smooth softmax is not supported");if(r.dims.length!==3&&r.dims.length!==5)throw new Error("Input query is expected to have 3 or 5 dimensions");let u=!1,d=r.dims[0],c=r.dims[1],m=r.dims.length===3?u?r.dims[2]/3:r.dims[2]:t.numHeads*r.dims[4],g=c,y=0,b=!a||a.dims.length===0,v=Math.floor(b?m/(t.numHeads+2*t.kvNumHeads):m/t.numHeads);b&&(m=v*t.numHeads);let I=i&&i.dims.length!==0,z=s&&s.dims.length!==0;if(I&&i.dims.length===4&&i.dims[0]===d&&i.dims[1]!==t.kvNumHeads&&i.dims[2]===t.kvNumHeads&&i.dims[3]===v)throw new Error("BSNH pastKey/pastValue is not supported");if(I&&z){if(i.dims.length!==4)throw new Error('Input "past_key" is expected to have 4 dimensions');if(s.dims.length!==4)throw new Error('Input "past_value" is expected to have 4 dimensions');y=i.dims[2]}else if(I||z)throw new Error('Input "past_key" and "past_value" shall be both present or both absent');let S=1;if(a&&a.dims.length>0){if(r.dims.length!==3)throw new Error('Input "query" is expected to have 3 dimensions when key is given');if(a.dims.length<3||a.dims.length>5)throw new Error('Input "key" is expected to have 3, 4, or 5 dimensions');if(r.dims[0]!==a.dims[0])throw new Error('Input "query" and "key" shall have same dim 0 (batch size)');if(a.dims.length===3){if(r.dims[2]%a.dims[2]!==0)throw new Error('Dimension 2 of "query" should be a multiple of "key"');g=a.dims[1]}else if(a.dims.length===5){if(a.dims[2]!==t.numHeads||a.dims[3]!==2||a.dims[4]!==v)throw new Error('Expect "key" shape (batch_size, kv_sequence_length, num_heads, 2, head_size) for packed kv');if(n)throw new Error('Expect "value" be none when "key" has packed kv format.');g=a.dims[1]}else{if(a.dims[1]!==t.numHeads||a.dims[3]!==v)throw new Error('Expect "key" shape (batch_size, num_heads, kv_sequence_length, head_size) for past_key');g=a.dims[2]}}else{if(r.dims.length!==3&&r.dims.length!==5)throw new Error('Input "query" is expected to have 3 or 5 dimensions when key is empty');if(r.dims.length===5&&(r.dims[2]!==t.numHeads||r.dims[3]!==3))throw new Error('Expect "query" shape (batch_size, kv_sequence_length, num_heads, 3, head_size) for packed kv');S=3}let k=0,R=!1,C=t.kvNumHeads?v*t.kvNumHeads:m;if(n&&n.dims.length>0){if(n.dims.length!==3&&n.dims.length!==4)throw new Error('Input "value" is expected to have 3 or 4 dimensions');if(r.dims[0]!==n.dims[0])throw new Error('Input "query" and "value" shall have same dim 0 (batch_size)');if(n.dims.length===3){if(g!==n.dims[1])throw new Error('Input "key" and "value" shall have the same dim 1 (kv_sequence_length)');C=n.dims[2]}else{if(g!==n.dims[2])throw new Error('Input "past_key" and "past_value" shall have the same dim 2 (kv_sequence_length)');C=n.dims[1]*n.dims[3],R=!0}}let D=e.length>4?e[5]:void 0;if(D){if(D.dims.length===0)throw new Error("seqlens_k must be at least 1D, got scalar.");let M=D.dims.reduce((N,T)=>N*T,1);if(M!==d)throw new Error(`seqlens_k must have batch_size (${d}) elements, got ${M}.`);for(let N=0;N<D.dims.length;N++)if(D.dims[N]!==1&&D.dims[N]!==d)throw new Error(`seqlens_k has unexpected shape. Each dimension must be 1 or batch_size (${d}), got dims[${N}] = ${D.dims[N]}.`)}return{batchSize:d,sequenceLength:c,pastSequenceLength:y,kvSequenceLength:g,totalSequenceLength:-1,maxSequenceLength:-1,inputHiddenSize:0,hiddenSize:m,vHiddenSize:C,headSize:v,vHeadSize:Math.floor(C/t.kvNumHeads),numHeads:t.numHeads,kvNumHeads:t.kvNumHeads,nReps:t.numHeads/t.kvNumHeads,pastPresentShareBuffer:!1,maskType:k,scale:t.scale,broadcastResPosBias:!1,passPastInKv:R,qkvFormat:S}},kp=Le({perm:[0,2,1,3]}),ss=(e,t,r)=>{let a=t,n=r.kvNumHeads;return t.dims.length===3&&r.kvSequenceLength!==0&&(a=t.reshape([r.batchSize,r.kvSequenceLength,n,r.headSize]),a=e.compute(bt(a,kp.perm),{inputs:[a],outputs:[-1]})[0]),a},Sp=(e,t,r,a)=>{let n=7,i=["type","type"],s=[e*t],u=e*t,d=[{type:12,data:u},{type:12,data:t},{type:12,data:e}],c=m=>{let g=G("seq_lens",r.dataType,r.dims),y=G("total_seq_lens",a.dataType,a.dims),b=ue("pos_ids",n,s),v=[{name:"output_size",type:"u32"},{name:"sequence_length",type:"u32"},{name:"batch_size",type:"u32"}];return`
  ${m.registerUniforms(v).declareVariables(g,y,b)}
  ${m.mainStart()}
    ${m.guardAgainstOutOfBoundsWorkgroupSizes("uniforms.output_size")}
    let total_sequence_length = u32(${y.getByOffset("0")});
    let is_subsequent_prompt = uniforms.sequence_length > 1 && uniforms.sequence_length != total_sequence_length;
    let is_first_prompt = !is_subsequent_prompt && uniforms.sequence_length == total_sequence_length;
    let batch_idx = global_idx / uniforms.sequence_length;
    let sequence_idx = i32(global_idx % uniforms.sequence_length);
    var pos_id: i32 = 0;
    let seqlen = ${g.getByOffset("batch_idx")};
    let total_seqlen = seqlen + 1;
    if (is_first_prompt) {
      if (sequence_idx < total_seqlen) {
        pos_id = sequence_idx;
      } else {
        pos_id = 1;
      }
      ${b.setByOffset("global_idx","pos_id")}
    } else if (is_subsequent_prompt) {
      let past_seqlen = total_seqlen - i32(uniforms.sequence_length);
      if (past_seqlen + sequence_idx < total_seqlen) {
        pos_id = past_seqlen + sequence_idx;
      } else {
        pos_id = 1;
      }
      ${b.setByOffset("global_idx","pos_id")}
    } else if (global_idx < uniforms.batch_size) {
      ${b.setByOffset("global_idx","seqlen")}
    };
  }
  `};return{name:"GeneratePositionIds",shaderCache:{hint:`${e};${t}`,inputDependencies:i},getRunData:()=>({outputs:[{dims:s,dataType:n}],dispatchGroup:{x:Math.ceil(u/64)},programUniforms:d}),getShaderSource:c}},Th=(e,t)=>{if(e.inputs.length>14&&e.inputs[14]||e.inputs.length>15&&e.inputs[15])throw new Error("GroupQueryAttention (JSEP): q_norm_weight / k_norm_weight inputs are not supported. The per-head Q/K RMS normalization prologue is implemented only on the CUDA and native WebGPU EPs.");let r=xp(e.inputs,t);if(e.inputs[0].dims.length===5)throw new Error("Packed QKV is not implemented");if(e.inputs[1]?.dims.length===5)throw new Error("Packed KV is not implemented");let a=e.inputs[0],n=e.inputs[1]&&e.inputs[1].dims.length>0?e.inputs[1]:void 0,i=e.inputs[2]&&e.inputs[2].dims.length>0?e.inputs[2]:void 0,s=e.inputs[3]&&e.inputs[3].dims.length!==0?e.inputs[3]:void 0,u=e.inputs[4]&&e.inputs[4].dims.length!==0?e.inputs[4]:void 0,d=e.inputs.length>4?e.inputs[5]:void 0,c=e.inputs.length>5?e.inputs[6]:void 0,m=r.kvNumHeads?r.kvNumHeads:r.numHeads,g=Le({axis:2,numOutputs:3,splitSizes:[r.numHeads*r.headSize,m*r.headSize,m*r.headSize]}),[y,b,v]=!n&&!i?e.compute(Ms([a],g),{inputs:[a],outputs:[-1,-1,-1]}):[a,n,i],I,z;if(t.doRotary){let C=e.compute(Sp(r.batchSize,r.sequenceLength,d,c),{inputs:[d,c],outputs:[-1]})[0],D=e.inputs[7],M=e.inputs[8],N=Le({interleaved:t.rotaryInterleaved!==0,numHeads:r.numHeads,rotaryEmbeddingDim:0,scale:t.scale}),T=[y,C,D,M],K=[-1];I=e.compute(Nn(T,N),{inputs:T,outputs:K})[0],T.splice(0,1,b);let X=Le({interleaved:t.rotaryInterleaved!==0,numHeads:r.kvNumHeads,rotaryEmbeddingDim:0,scale:t.scale});z=e.compute(Nn(T,X),{inputs:T,outputs:K})[0]}let S=Ba(e,r.batchSize,r.numHeads,r.sequenceLength,r.headSize,t.doRotary?I:y,void 0,0),k=ss(e,t.doRotary?z:b,r),R=ss(e,v,r);Ua(e,S,k,R,void 0,void 0,s,u,void 0,r,d,c)}}),J_=Z(()=>{"use strict";ge(),ve(),gr(),be(),os=(e,t,r,a,n,i,s,u)=>{let d=et(i),c=d===1?"f32":`vec${d}f`,m=d===1?"vec2f":`mat2x${d}f`,g=n*s,y=64;g===1&&(y=256);let b=[n,s,i/d],v=[n,s,2],I=["rank","type","type"],z=[];z.push(...ce(b,v));let S=k=>{let R=G("x",t.dataType,3,d),C=G("scale",r.dataType,r.dims),D=G("bias",a.dataType,a.dims),M=ue("output",1,3,2),N=[R,C,D,M];return`
  var<workgroup> workgroup_shared : array<${m}, ${y}>;
  const workgroup_size = ${y}u;
  ${k.declareVariables(...N)}
  ${k.mainStart(y)}
    let batch = workgroup_index / uniforms.x_shape[1];
    let channel = workgroup_index % uniforms.x_shape[1];
    let hight = uniforms.x_shape[2];
    // initialize workgroup memory
    var sum = ${c}(0);
    var squared_sum = ${c}(0);
    for (var h = local_idx; h < hight; h += workgroup_size) {
      let value = ${c}(${R.get("batch","channel","h")});
      sum += value;
      squared_sum += value * value;
    }
    workgroup_shared[local_idx] = ${m}(sum, squared_sum);
    workgroupBarrier();

    for (var currSize = workgroup_size >> 1;  currSize > 0; currSize = currSize >> 1) {
      if (local_idx < currSize) {
        workgroup_shared[local_idx] = workgroup_shared[local_idx] + workgroup_shared[local_idx + currSize];
      }
      workgroupBarrier();
    }
    if (local_idx == 0) {
      let sum_final = ${hr("workgroup_shared[0][0]",d)} / f32(hight * ${d});
      let squared_sum_final = ${hr("workgroup_shared[0][1]",d)} / f32(hight * ${d});

      let inv_std_dev = inverseSqrt(squared_sum_final - sum_final * sum_final + f32(${u}));
      let channel_scale = inv_std_dev * f32(scale[channel]);
      let channel_shift = f32(bias[channel]) - sum_final * channel_scale;
      output[workgroup_index] = vec2f(channel_scale, channel_shift);
    }
  }`};return e.compute({name:"InstanceNormComputeChannelScaleShift",shaderCache:{hint:`${d};${u};${y}`,inputDependencies:I},getRunData:()=>({outputs:[{dims:v,dataType:1}],dispatchGroup:{x:g},programUniforms:z}),getShaderSource:S},{inputs:[t,r,a],outputs:[-1]})[0]},Ep=(e,t,r)=>{let a=t[0].dims,n=a,i=2,s=a[0],u=a[1],d=q.sizeFromDimension(a,i),c=et(d),m=q.size(n)/c,g=os(e,t[0],t[1],t[2],s,d,u,r.epsilon),y=[s,u,d/c],b=[s,u],v=["type","none"],I=z=>{let S=G("x",t[0].dataType,y.length,c),k=G("scale_shift",1,b.length,2),R=ue("output",t[0].dataType,y.length,c),C=[S,k,R];return`
  ${z.registerUniform("output_size","u32").declareVariables(...C)}
  ${z.mainStart()}
  ${z.guardAgainstOutOfBoundsWorkgroupSizes("uniforms.output_size")}
      let outputIndices = ${R.offsetToIndices("global_idx")};
      let batch = outputIndices[0];
      let channel = outputIndices[1];
      let scale_shift = ${k.getByIndices("vec2<u32>(batch, channel)")};
      let value = ${S.getByOffset("global_idx")} * ${R.type.value}(scale_shift.x) + ${R.type.value}(scale_shift.y);
      ${R.setByOffset("global_idx","value")};
  }`};e.compute({name:"InstanceNormalization",shaderCache:{hint:`${c}`,inputDependencies:v},getRunData:()=>({outputs:[{dims:n,dataType:t[0].dataType}],dispatchGroup:{x:Math.ceil(m/64)},programUniforms:[{type:12,data:m},...ce(y,b,y)]}),getShaderSource:I},{inputs:[t[0],g]})},Tp=(e,t,r)=>{let a=t[0].dims,n=a,i=a[0],s=a[a.length-1],u=q.sizeFromDimension(a,1)/s,d=et(s),c=q.size(n)/d,m=[{type:12,data:u},{type:12,data:Math.floor(s/d)}],g=["type","type"],y=!1,b=[0,a.length-1];for(let S=0;S<a.length-2;S++)y=y||a[S+1]!==1,b.push(S+1);y=y&&a[a.length-1]!==1;let v=y?e.compute(bt(e.inputs[0],b),{inputs:[e.inputs[0]],outputs:[-1]})[0]:e.inputs[0].reshape(Array.from({length:a.length},(S,k)=>a[b[k]])),I=os(e,v,t[1],t[2],i,u,s,r.epsilon),z=S=>{let k=st(t[0].dataType),R=d===1?"vec2f":`mat${d}x2f`,C=N=>{let T=N===0?"x":"y",K=d===1?"f32":`vec${d}f`;switch(d){case 1:return`${k}(${K}(scale.${T}))`;case 2:return`vec2<${k}>(${K}(scale[0].${T}, scale[1].${T}))`;case 4:return`vec4<${k}>(${K}(scale[0].${T}, scale[1].${T}, scale[2].${T}, scale[3].${T}))`;default:throw new Error(`Not supported compoents ${d}`)}},D=G("input",t[0].dataType,t[0].dims,d),M=ue("output",t[0].dataType,n,d);return`
  @group(0) @binding(0) var<storage, read> input : array<${D.type.storage}>;
  @group(0) @binding(1) var<storage, read> scale_input : array<${R}>;
  @group(0) @binding(2) var<storage, read_write> output : array<${M.type.storage}>;
  struct Uniforms {H: u32, C : u32};
  @group(0) @binding(3) var<uniform> uniforms: Uniforms;

  ${S.mainStart()}
    let current_image_number = global_idx / (uniforms.C * uniforms.H);
    let current_channel_number = global_idx % uniforms.C;

    let scale_offset = current_image_number * uniforms.C + current_channel_number;
    let scale = scale_input[scale_offset];
    output[global_idx] = fma(input[global_idx], ${C(0)}, ${C(1)});
  }`};e.compute({name:"InstanceNormalizationNHWC",shaderCache:{hint:`${d}`,inputDependencies:g},getRunData:()=>({outputs:[{dims:n,dataType:t[0].dataType}],dispatchGroup:{x:Math.ceil(c/64)},programUniforms:m}),getShaderSource:z},{inputs:[t[0],I]})},Ih=(e,t)=>{t.format==="NHWC"?Tp(e,e.inputs,t):Ep(e,e.inputs,t)}}),e1=Z(()=>{"use strict";ge(),ve(),be(),Ip=e=>{if(!e||e.length<2)throw new Error("layerNorm requires at least 2 inputs.")},zp=(e,t,r)=>{let a=t.simplified,n=e[0].dims,i=e[1],s=!a&&e[2],u=n,d=q.normalizeAxis(t.axis,n.length),c=q.sizeToDimension(n,d),m=q.sizeFromDimension(n,d),g=q.size(i.dims),y=s?q.size(s.dims):0;if(g!==m||s&&y!==m)throw new Error(`Size of X.shape()[axis:] == ${m}.
       Size of scale and bias (if provided) must match this.
       Got scale size of ${g} and bias size of ${y}`);let b=[];for(let D=0;D<n.length;++D)D<d?b.push(n[D]):b.push(1);let v=et(m),I=["type","type"],z=[{type:12,data:c},{type:1,data:m},{type:12,data:Math.floor(m/v)},{type:1,data:t.epsilon}];s&&I.push("type");let S=r>1,k=r>2,R=D=>{let M=st(e[0].dataType),N=[G("x",e[0].dataType,e[0].dims,v),G("scale",i.dataType,i.dims,v)];s&&N.push(G("bias",s.dataType,s.dims,v)),N.push(ue("output",e[0].dataType,u,v)),S&&N.push(ue("mean_data_output",1,b)),k&&N.push(ue("inv_std_output",1,b));let T=[{name:"norm_count",type:"u32"},{name:"norm_size",type:"f32"},{name:"norm_size_vectorized",type:"u32"},{name:"epsilon",type:"f32"}];return`
  ${D.registerUniforms(T).declareVariables(...N)}
  ${D.mainStart()}
    ${D.guardAgainstOutOfBoundsWorkgroupSizes("uniforms.norm_count")}
    let offset = global_idx * uniforms.norm_size_vectorized;
    var mean_vector = ${Ts("f32",v)};
    var mean_square_vector = ${Ts("f32",v)};

    for (var h: u32 = 0u; h < uniforms.norm_size_vectorized; h++) {
      let value = ${Jr(M,v,"x[h + offset]")};
      mean_vector += value;
      mean_square_vector += value * value;
    }
    let mean = ${hr("mean_vector",v)} / uniforms.norm_size;
    let inv_std_dev = inverseSqrt(${hr("mean_square_vector",v)} / uniforms.norm_size ${a?"":"- mean * mean"} + uniforms.epsilon);

    for (var j: u32 = 0; j < uniforms.norm_size_vectorized; j++) {
      let f32input = ${Jr(M,v,"x[j + offset]")};
      let f32scale = ${Jr(M,v,"scale[j]")};
      output[j + offset] = ${N[0].type.value}((f32input ${a?"":"- mean"}) * inv_std_dev * f32scale
        ${s?`+ ${Jr(M,v,"bias[j]")}`:""}
      );
    }

    ${S?"mean_data_output[global_idx] = mean":""};
    ${k?"inv_std_output[global_idx] = inv_std_dev":""};
  }`},C=[{dims:u,dataType:e[0].dataType}];return S&&C.push({dims:b,dataType:1}),k&&C.push({dims:b,dataType:1}),{name:"LayerNormalization",shaderCache:{hint:`${v};${r};${a}`,inputDependencies:I},getRunData:()=>({outputs:C,dispatchGroup:{x:Math.ceil(c/64)},programUniforms:z}),getShaderSource:R}},zh=(e,t)=>{Ip(e.inputs),e.compute(zp(e.inputs,t,e.outputCount))}}),t1=Z(()=>{"use strict";ve(),lo(),po(),Cp=e=>{if(!e||e.length!==2)throw new Error("MatMul requires 2 inputs.");if(e[0].dims[e[0].dims.length-1]!==e[1].dims[e[1].dims.length-2])throw new Error("shared dimension does not match.")},Ch=e=>{Cp(e.inputs);let t=ea.calcShape(e.inputs[0].dims,e.inputs[1].dims,!0);if(!t)throw new Error("Can't use matmul on the given tensors");let r=t[t.length-1],a=e.inputs[0].dims[e.inputs[0].dims.length-1];if(r<8&&a<8)e.compute(uo(e.inputs,{activation:""},t));else{let n=t[t.length-2],i=q.size(e.inputs[0].dims.slice(0,-2)),s=q.size(e.inputs[1].dims.slice(0,-2));if(i!==1&&n===1&&s===1){let u=e.inputs[0].reshape([1,i,a]),d=e.inputs[1].reshape([1,a,r]),c=[1,i,r],m=[u,d];e.compute(Mn(m,{activation:""},t,c),{inputs:m})}else e.compute(Mn(e.inputs,{activation:""},t))}}}),r1=Z(()=>{"use strict";ge(),ve(),tt(),be(),Ap=(e,t)=>{if(e.length<3||e.length>4)throw new Error("MatMulNBits requires 3 or 4 inputs");let r=e[0],a=r.dims.length;if(r.dims[a-1]!==t.k)throw new Error("The last dim of input shape does not match the k value");let n=Math.floor((t.k+t.blockSize-1)/t.blockSize),i=t.blockSize/8*t.bits,s=e[1];if(!q.areEqual(s.dims,[t.n,n,i]))throw new Error("The second inputs must be 3D tensor with shape N X nBlocksPerCol X blobSize");let u=e[2].dims;if(q.size(u)!==t.n*n)throw new Error("scales input size error.");if(e.length===4){let d=e[3].dims,c=t.n*(t.bits===8?n:Math.floor((n*t.bits+7)/8));if(q.size(d)!==c)throw new Error("zeroPoints input size error.")}},Rp=(e,t)=>{let r=e[0].dims,a=r.length,n=r[a-2],i=t.k,s=t.n,u=r.slice(0,a-2),d=q.size(u),c=e[1].dims[2]/4,m=e[0].dataType,g=et(t.k),y=et(c),b=et(s),v=u.concat([n,s]),I=n>1&&s/b%2===0?2:1,z=q.size(v)/b/I,S=64,k=[],R=[d,n,i/g],C=q.convertShape(e[1].dims).slice();C.splice(-1,1,c/y),k.push(...ce(R)),k.push(...ce(C)),k.push(...ce(e[2].dims)),e.length===4&&k.push(...ce(q.convertShape(e[3].dims)));let D=[d,n,s/b];k.push(...ce(D));let M=N=>{let T=R.length,K=G("a",e[0].dataType,T,g),X=G("b",12,C.length,y),oe=G("scales",e[2].dataType,e[2].dims.length),ne=[K,X,oe],H=e.length===4?G("zero_points",12,e[3].dims.length):void 0;H&&ne.push(H);let ee=D.length,L=ue("output",e[0].dataType,ee,b),Q=st(e[0].dataType),Y=(()=>{switch(g){case 1:return`array<${Q}, 8>`;case 2:return`mat4x2<${Q}>`;case 4:return`mat2x4<${Q}>`;default:throw new Error(`${g}-component is not supported.`)}})(),Te=Math.floor(32/t.bits),me=Math.floor(Te/8),_e=()=>{let re="";for(let se=0;se<me;se++){let Ge=se*t.bits*4,ht=Ge+t.bits;re+=`
          // reuse a data (pass ${se})
            var input_offset${se>0?se:""} = ${se===0?K.indicesToOffset(`${K.type.indices}(batch, row, word_offset)`):"input_offset"};
            var a_data${se>0?se:""}: ${Y};
            for (var j${se>0?se:""}: u32 = 0; j${se>0?se:""} < ${8/g}; j${se>0?se:""}++) {
              a_data${se>0?se:""}[j${se>0?se:""}] = ${K.getByOffset(`input_offset${se>0?se:""}`)};
              input_offset${se>0?se:""}++;
            }
          `;for(let Qe=0;Qe<b*I;Qe++)re+=`
            b_value = ${y===1?`b${Qe}_data`:`b${Qe}_data[i]`};
            ${t.bits===2?`{
              let half_word = b_value >> ${se*16}u;
              let byte_lo = half_word & 0xFFu;
              let byte_hi = (half_word >> 8u) & 0xFFu;
              let spread_word = (byte_lo & 0xFu) | ((byte_lo >> 4u) << 8u) | ((byte_hi & 0xFu) << 16u) | ((byte_hi >> 4u) << 24u);
              b_value_lower = unpack4xU8(spread_word & b_mask);
              b_value_upper = unpack4xU8((spread_word >> 2u) & b_mask);
            }`:`b_value_lower = unpack4xU8((b_value >> ${Ge}u) & b_mask);
            b_value_upper = unpack4xU8((b_value >> ${ht}u) & b_mask);`}
            b_quantized_values = ${Y}(${Array.from({length:4},(Ke,nt)=>`${Q}(b_value_lower[${nt}]), ${Q}(b_value_upper[${nt}])`).join(", ")});
            b_dequantized_values = ${g===1?`${Y}(${Array.from({length:8},(Ke,nt)=>`(b_quantized_values[${nt}] - ${H?`zero_point${Qe}`:"zero_point"}) * scale${Qe}`).join(", ")});`:`(b_quantized_values - ${Y}(${Array(8).fill(`${H?`zero_point${Qe}`:"zero_point"}`).join(",")})) * scale${Qe};`};
            workgroup_shared[local_id.x * ${I} + ${Math.floor(Qe/b)}]${b>1?`[${Qe%b}]`:""} += ${Array.from({length:8/g},(Ke,nt)=>`${g===1?`a_data${se>0?se:""}[${nt}] * b_dequantized_values[${nt}]`:`dot(a_data${se>0?se:""}[${nt}], b_dequantized_values[${nt}])`}`).join(" + ")};
          `}return re},j=()=>{let re=`
            var col_index = col * ${b};
            ${H?`
            let zero_point_values_per_byte: u32 = ${Math.floor(8/t.bits)}u;
            let zero_point_bytes_per_col = (nBlocksPerCol + zero_point_values_per_byte - 1u) / zero_point_values_per_byte;
            var zero_point_byte_count: u32;
            var zero_point_word_index: u32;
            var zero_point_byte_offset: u32;
            let zero_point_sub_offset: u32 = block % zero_point_values_per_byte;
            var zero_point_bits_offset: u32;
            var zero_point_word: u32;`:`
            // The default zero point is ${Math.pow(2,t.bits-1)} for unsigned ${t.bits}-bit quantization.
            let zero_point = ${Q}(${Math.pow(2,t.bits-1).toFixed(1)});`}
            `;for(let se=0;se<b*I;se++)re+=`
            let scale${se} = ${oe.getByOffset("col_index * nBlocksPerCol + block")};
            ${H?`
            zero_point_byte_count = col_index * zero_point_bytes_per_col + (block / zero_point_values_per_byte);
            zero_point_word_index = zero_point_byte_count >> 0x2u;
            zero_point_byte_offset = zero_point_byte_count & 0x3u;
            zero_point_bits_offset = (zero_point_byte_offset << 3) + (zero_point_sub_offset * ${t.bits}u);
            zero_point_word = ${H.getByOffset("zero_point_word_index")} >> zero_point_bits_offset;
            let zero_point${se} = ${Q}((zero_point_word) & ${t.bits===2?"0x3u":"0xFu"});`:""}
            col_index += 1;`;return re},ie=()=>{let re=`col_index = col * ${b};`;for(let se=0;se<b*I;se++)re+=`
            let b${se}_data = ${X.getByIndices(`${X.type.indices}(col_index, block, word)`)};
            col_index += 1;`;return re+=`
            var b_value: u32;
            let b_mask: u32 = ${t.bits===2?"0x03030303u":"0x0F0F0F0Fu"};
            var b_value_lower: vec4<u32>;
            var b_value_upper: vec4<u32>;
            var b_quantized_values: ${Y};
            var b_dequantized_values: ${Y};`,re};return`
        var<workgroup> workgroup_shared: array<${L.type.value}, ${I*S}>;
        ${N.declareVariables(...ne,L)}
        ${N.mainStart([S,1,1])}
          let output_indices = ${L.offsetToIndices(`(global_idx / ${S}) * ${I}`)};
          let col = output_indices[2];
          let row = output_indices[1];
          let batch = output_indices[0];
          let nBlocksPerCol = uniforms.b_shape[1];

          for (var block = local_id.x; block < nBlocksPerCol; block += ${S}) {
            //process one block
            var word_offset: u32 = block * ${t.blockSize/g};
            ${j()}
            for (var word: u32 = 0; word < ${c}; word += ${y}) {
              ${ie()}
              for (var i: u32 = 0; i < ${y}; i++) {
                ${_e()}
                word_offset += ${Te/g};
              }
            }
          }
          workgroupBarrier();

          if (local_id.x < ${I}) {
            var output_value: ${L.type.value} = ${L.type.value}(0);
            var workgroup_shared_offset: u32 = local_id.x;
            for (var b: u32 = 0u; b < ${S}u; b++) {
              output_value += workgroup_shared[workgroup_shared_offset];
              workgroup_shared_offset += ${I};
            }
            ${L.setByIndices(`${L.type.indices}(batch, row, col + local_id.x)`,"output_value")};
          }
        }`};return{name:"MatMulNBits",shaderCache:{hint:`${t.blockSize};${t.bits};${g};${y};${b};${I};${S}`,inputDependencies:Array(e.length).fill("rank")},getRunData:()=>({outputs:[{dims:v,dataType:m}],dispatchGroup:{x:z},programUniforms:k}),getShaderSource:M}},Op=(e,t)=>{let r=e[0].dims,a=r.length,n=r[a-2],i=t.k,s=t.n,u=r.slice(0,a-2),d=q.size(u),c=e[1].dims[2]/4,m=e[0].dataType,g=et(t.k),y=et(c),b=u.concat([n,s]),v=128,I=s%8===0?8:s%4===0?4:1,z=v/I,S=Math.floor(32/t.bits),k=z*y*S,R=k/g,C=k/t.blockSize,D=q.size(b)/I,M=[],N=[d,n,i/g],T=q.convertShape(e[1].dims).slice();T.splice(-1,1,c/y),M.push(...ce(N)),M.push(...ce(T)),M.push(...ce(e[2].dims)),e.length===4&&M.push(...ce(q.convertShape(e[3].dims)));let K=[d,n,s];M.push(...ce(K));let X=oe=>{let ne=N.length,H=G("a",e[0].dataType,ne,g),ee=G("b",12,T.length,y),L=G("scales",e[2].dataType,e[2].dims.length),Q=[H,ee,L],Y=e.length===4?G("zero_points",12,e[3].dims.length):void 0;Y&&Q.push(Y);let Te=K.length,me=ue("output",e[0].dataType,Te),_e=st(e[0].dataType),j=()=>{switch(g){case 1:return`
          let a_data0 = vec4<${_e}>(sub_a[word_offset], sub_a[word_offset + 1], sub_a[word_offset + 2], sub_a[word_offset + 3]);
          let a_data1 = vec4<${_e}>(sub_a[word_offset + 4], sub_a[word_offset + 5], sub_a[word_offset + 6], sub_a[word_offset + 7]);`;case 2:return`
          let a_data0 = vec4<${_e}>(sub_a[word_offset], sub_a[word_offset + 1]);
          let a_data1 = vec4<${_e}>(sub_a[word_offset + 2], sub_a[word_offset + 3]);`;case 4:return`
          let a_data0 = sub_a[word_offset];
          let a_data1 = sub_a[word_offset + 1];`;default:throw new Error(`${g}-component is not supported.`)}};return`
        var<workgroup> sub_a: array<${H.type.value}, ${R}>;
        var<workgroup> inter_results: array<array<${me.type.value}, ${z}>, ${I}>;
        ${oe.declareVariables(...Q,me)}
        ${oe.mainStart([z,I,1])}
          let output_indices = ${me.offsetToIndices(`workgroup_index * ${I}`)};
          let col = output_indices[2];
          let row = output_indices[1];
          let batch = output_indices[0];
          let n_blocks_per_col = uniforms.b_shape[1];
          let num_tiles =  (n_blocks_per_col - 1) / ${C} + 1;

          // Loop over shared dimension.
          for (var tile: u32 = 0; tile < num_tiles; tile += 1) {
            let a_col_start = tile * ${R};
            // load one tile A data into shared memory.
            for (var a_offset = local_idx; a_offset < ${R}; a_offset += ${v})
            {
              let a_col = a_col_start + a_offset;
              if (a_col < uniforms.a_shape[2])
              {
                sub_a[a_offset] = ${H.getByIndices(`${H.type.indices}(batch, row, a_col)`)};
              } else {
                sub_a[a_offset] = ${H.type.value}(0);
              }
            }
            workgroupBarrier();

            // each thread process one block
            let b_row = col + local_id.y;
            let block = tile * ${C} + local_id.x;
            ${Y?`
            let zero_point_values_per_byte: u32 = ${Math.floor(8/t.bits)}u;
            let zero_point_bytes_per_col = (n_blocks_per_col + zero_point_values_per_byte - 1u) / zero_point_values_per_byte;
            let zero_point_byte_count = b_row * zero_point_bytes_per_col + (block / zero_point_values_per_byte);
            let zero_point_word_index = zero_point_byte_count >> 0x2u;
            let zero_point_byte_offset = zero_point_byte_count & 0x3u;
            let zero_point_sub_offset: u32 = block % zero_point_values_per_byte;
            let zero_point_bits_offset = (zero_point_byte_offset << 3) + (zero_point_sub_offset * ${t.bits}u);
            let zero_point_word = ${Y.getByOffset("zero_point_word_index")} >> zero_point_bits_offset;
            let zero_point = ${_e}((zero_point_word) & ${t.bits===2?"0x3u":"0xFu"});`:`
            // The default zero point is ${Math.pow(2,t.bits-1)} for unsigned ${t.bits}-bit quantization.
            let zero_point = ${_e}(${Math.pow(2,t.bits-1).toFixed(1)});`}
            let scale = ${L.getByOffset("b_row * n_blocks_per_col + block")};
            let b_data = ${ee.getByIndices(`${ee.type.indices}(b_row, block, 0)`)};
            var word_offset = local_id.x * ${t.blockSize/g};
            for (var i: u32 = 0; i < ${y}; i++) {
              let b_value = ${y===1?"b_data":"b_data[i]"};
              ${(()=>{let ie=Math.floor(S/8),re="";for(let se=0;se<ie;se++){let Ge=se*t.bits*4,ht=Ge+t.bits;re+=`
              ${j()}
              {${t.bits===2?`
                let half_word = b_value >> ${se*16}u;
                let byte_lo = half_word & 0xFFu;
                let byte_hi = (half_word >> 8u) & 0xFFu;
                let spread_word = (byte_lo & 0xFu) | ((byte_lo >> 4u) << 8u) | ((byte_hi & 0xFu) << 16u) | ((byte_hi >> 4u) << 24u);
                let b_value_lower = unpack4xU8(spread_word & 0x03030303u);
                let b_value_upper = unpack4xU8((spread_word >> 2u) & 0x03030303u);`:`
                let b_value_lower = unpack4xU8((b_value >> ${Ge}u) & 0x0F0F0F0Fu);
                let b_value_upper = unpack4xU8((b_value >> ${ht}u) & 0x0F0F0F0Fu);`}
                let b_quantized_values = mat2x4<${_e}>(${Array.from({length:4},(Qe,Ke)=>`${_e}(b_value_lower[${Ke}]), ${_e}(b_value_upper[${Ke}])`).join(", ")});
                let b_dequantized_values = (b_quantized_values - mat2x4<${_e}>(${Array(8).fill("zero_point").join(",")})) * scale;
                inter_results[local_id.y][local_id.x] += ${Array.from({length:2},(Qe,Ke)=>`${`dot(a_data${Ke}, b_dequantized_values[${Ke}])`}`).join(" + ")};
              }
              word_offset += ${8/g};`}return re})()}
            }
            workgroupBarrier();
          }

          if (local_idx < ${I}) {
            var output_value: ${me.type.value} = ${me.type.value}(0);
            for (var b = 0u; b < ${z}; b++) {
              output_value += inter_results[local_idx][b];
            }
            if (col + local_idx < uniforms.output_shape[2])
            {
              ${me.setByIndices(`${me.type.indices}(batch, row, col + local_idx)`,"output_value")}
            }
          }
        }`};return{name:"BlockwiseMatMulNBits32",shaderCache:{hint:`${t.blockSize};${g};${y};${z};${I}`,inputDependencies:Array(e.length).fill("rank")},getRunData:()=>({outputs:[{dims:b,dataType:m}],dispatchGroup:{x:D},programUniforms:M}),getShaderSource:X}},Ah=(e,t)=>{Ap(e.inputs,t),t.blockSize===32&&e.adapterInfo.isVendor("intel")&&e.adapterInfo.isArchitecture("gen-12lp")?e.compute(Op(e.inputs,t)):e.compute(Rp(e.inputs,t))},Rh=e=>Le(e)}),a1=Z(()=>{"use strict";ge(),ve(),be(),Dp=e=>{if(!e||e.length<1)throw new Error("Too few inputs");if(e[0].dataType!==1&&e[0].dataType!==10)throw new Error("Input type must be float or float16.");if(e.length>=2){let t=e[0].dims.length*2===e[1].dims[0];if(e.length===4&&(t=e[3].dims[0]*2===e[1].dims[0]),!t)throw new Error("The pads should be a 1D tensor of shape [2 * input_rank] or [2 * num_axes].")}},Bp=(e,t,r)=>{let a="";for(let n=t-1;n>=0;--n)a+=`
            k = i32(${e.indicesGet("indices",n)}) - ${de("uniforms.pads",n,r)};
            if (k < 0) {
              break;
            }
            if (k >= i32(${de("uniforms.x_shape",n,t)})) {
              break;
            }
            offset += k * i32(${de("uniforms.x_strides",n,t)});
        `;return`
          value = ${e.type.value}(uniforms.constant_value);
          for (var i = 0; i < 1; i++) {
            var offset = 0;
            var k = 0;
            ${a}
            value = x[offset];
          }
      `},Mp=(e,t,r)=>{let a="";for(let n=t-1;n>=0;--n)a+=`
                k = i32(${e.indicesGet("indices",n)}) - ${de("uniforms.pads",n,r)};
                if (k < 0) {
                  k = -k;
                }
                {
                  let _2n_1 = 2 * (i32(${de("uniforms.x_shape",n,t)}) - 1);
                  k = k % _2n_1;
                  if(k >= i32(${de("uniforms.x_shape",n,t)})) {
                    k = _2n_1 - k;
                  }
                }
                offset += k * i32(${de("uniforms.x_strides",n,t)});
            `;return`
              var offset = 0;
              var k = 0;
              ${a}
              value = x[offset];
          `},Np=(e,t,r)=>{let a="";for(let n=t-1;n>=0;--n)a+=`
                k = i32(${e.indicesGet("indices",n)}) - ${de("uniforms.pads",n,r)};
                if (k < 0) {
                  k = 0;
                }
                if (k >= i32(${de("uniforms.x_shape",n,t)})) {
                  k = i32(${de("uniforms.x_shape",n,t)}) - 1;
                }
                offset += k * i32(${de("uniforms.x_strides",n,t)});
            `;return`
              var offset = 0;
              var k = 0;
              ${a}
              value = x[offset];
          `},Pp=(e,t,r)=>{let a="";for(let n=t-1;n>=0;--n)a+=`
                k = i32(${e.indicesGet("indices",n)}) - ${de("uniforms.pads",n,r)};
                if (k < 0)  {
                  k += i32(${de("uniforms.x_shape",n,t)}]);
                }
                if (k >= i32(${de("uniforms.x_shape",n,t)})) {
                  k -= i32(${de("uniforms.x_shape",n,t)});
                }
                offset += k * i32(${de("uniforms.x_strides",n,t)});
            `;return`
              var offset = 0;
              var k = 0;
              ${a}
              value = x[offset];
          `},Up=(e,t,r)=>{switch(r.mode){case 0:return Bp(e,t,r.pads.length);case 1:return Mp(e,t,r.pads.length);case 2:return Np(e,t,r.pads.length);case 3:return Pp(e,t,r.pads.length);default:throw new Error("Invalid mode")}},Lp=(e,t)=>{let r=q.padShape(e[0].dims.slice(),t.pads),a=e[0].dims,n=q.size(r),i=[{type:12,data:n},{type:6,data:t.pads}],s=e.length>=3&&e[2].data;t.mode===0&&i.push({type:s?e[2].dataType:1,data:t.value}),i.push(...ce(e[0].dims,r));let u=["rank"],d=c=>{let m=ue("output",e[0].dataType,r.length),g=G("x",e[0].dataType,a.length),y=g.type.value,b=Up(m,a.length,t),v=[{name:"output_size",type:"u32"},{name:"pads",type:"i32",length:t.pads.length}];return t.mode===0&&v.push({name:"constant_value",type:s?y:"f32"}),`
            ${c.registerUniforms(v).declareVariables(g,m)}
            ${c.mainStart()}
            ${c.guardAgainstOutOfBoundsWorkgroupSizes("uniforms.output_size")}

            let indices = ${m.offsetToIndices("global_idx")};

            var value = ${y}(0);
            ${b}
            output[global_idx] = value;
        }`};return{name:"Pad",shaderCache:{hint:`${t.mode}${s}`,inputDependencies:u},getRunData:()=>({outputs:[{dims:r,dataType:e[0].dataType}],dispatchGroup:{x:Math.ceil(q.size(r)/64)},programUniforms:i}),getShaderSource:d}},Fp=(e,t)=>{if(e.length>1){let r=e[1].getBigInt64Array(),a=e.length>=3&&e[2].data?e[2].dataType===10?e[2].getUint16Array()[0]:e[2].getFloat32Array()[0]:0,n=e[0].dims.length,i=new Int32Array(2*n).fill(0);if(e.length>=4){let u=e[3].getBigInt64Array();for(let d=0;d<u.length;d++)i[Number(u[d])]=Number(r[d]),i[Number(u[d])+n]=Number(r[d+u.length])}else r.forEach((u,d)=>i[Number(d)]=Number(u));let s=[];return i.forEach(u=>s.push(u)),{mode:t.mode,value:a,pads:s}}else return t},Oh=(e,t)=>{Dp(e.inputs);let r=Fp(e.inputs,t);e.compute(Lp(e.inputs,r),{inputs:[0]})}}),n1=Z(()=>{"use strict";xt(),ge(),ve(),be(),Ia=e=>{if(Xe.webgpu.validateInputContent&&(!e||e.length!==1))throw new Error("Pool ops requires 1 input.")},us=(e,t,r)=>{let a=t.format==="NHWC",n=e.dims.slice();a&&n.splice(1,0,n.pop());let i=Object.hasOwnProperty.call(t,"dilations"),s=t.kernelShape.slice(),u=t.strides.slice(),d=i?t.dilations.slice():[],c=t.pads.slice();Dn.adjustPoolAttributes(r,n,s,u,d,c);let m=Dn.computePoolOutputShape(r,n,u,d,s,c,t.autoPad,t.ceilMode),g=Object.assign({},t);i?Object.assign(g,{kernelShape:s,strides:u,pads:c,dilations:d,cacheKey:t.cacheKey}):Object.assign(g,{kernelShape:s,strides:u,pads:c,cacheKey:t.cacheKey});let y=m.slice();return y.push(y.splice(1,1)[0]),[g,a?y:m]},ls=(e,t)=>{let r=t.format==="NHWC",a=q.size(e),n=q.size(t.kernelShape),i=[{type:12,data:a},{type:12,data:n}],s=[{name:"outputSize",type:"u32"},{name:"kernelSize",type:"u32"}];if(t.kernelShape.length<=2){let u=t.kernelShape[t.kernelShape.length-1],d=t.strides[t.strides.length-1],c=t.pads[t.pads.length/2-1],m=t.pads[t.pads.length-1],g=!!(c+m);i.push({type:12,data:u},{type:12,data:d},{type:12,data:c},{type:12,data:m}),s.push({name:"kw",type:"u32"},{name:"sw",type:"u32"},{name:"pwStart",type:"u32"},{name:"pwEnd",type:"u32"});let y=!1;if(t.kernelShape.length===2){let b=t.kernelShape[t.kernelShape.length-2],v=t.strides[t.strides.length-2],I=t.pads[t.pads.length/2-2],z=t.pads[t.pads.length-2];y=!!(I+z),i.push({type:12,data:b},{type:12,data:v},{type:12,data:I},{type:12,data:z}),s.push({name:"kh",type:"u32"},{name:"sh",type:"u32"},{name:"phStart",type:"u32"},{name:"phEnd",type:"u32"})}return[i,s,!0,g,y]}else{if(r)throw new Error("Pooling with kernelShape.length > 2 is not supported for NHWC format.");let u=q.computeStrides(t.kernelShape);i.push({type:12,data:u},{type:12,data:t.pads},{type:12,data:t.strides}),s.push({name:"kernelStrides",type:"u32",length:u.length},{name:"pads",type:"u32",length:t.pads.length},{name:"strides",type:"u32",length:t.strides.length});let d=t.pads.reduce((c,m)=>c+m);return[i,s,!!d,!1,!1]}},ds=(e,t,r,a,n,i,s,u,d,c,m,g)=>{let y=n.format==="NHWC",b=t.type.value,v=ue("output",t.type.tensor,a);if(n.kernelShape.length<=2){let I="",z="",S="",k=r-(y?2:1);if(m?I=`
                for (var i: u32 = 0u; i < uniforms.kw; i++) {
                  xIndices[${k}] = indices[${k}] * uniforms.sw - uniforms.pwStart + i;
                  if (xIndices[${k}] < 0 || xIndices[${k}]
                      >= uniforms.x_shape[${k}]) {
                    pad++;
                    continue;
                  }
                  let x_val = x[${t.indicesToOffset("xIndices")}];
                  ${i}
                }`:I=`
                for (var i: u32 = 0u; i < uniforms.kw; i++) {
                  xIndices[${k}] = indices[${k}] * uniforms.sw - uniforms.pwStart + i;
                  let x_val = x[${t.indicesToOffset("xIndices")}];
                  ${i}
                }`,n.kernelShape.length===2){let R=r-(y?3:2);g?z=`
                for (var j: u32 = 0u; j < uniforms.kh; j++) {
                  xIndices[${R}] = indices[${R}] * uniforms.sh - uniforms.phStart + j;
                  if (xIndices[${R}] < 0 || xIndices[${R}] >= uniforms.x_shape[${R}]) {
                    pad += i32(uniforms.kw);
                    continue;
                  }
              `:z=`
                for (var j: u32 = 0u; j < uniforms.kh; j++) {
                  xIndices[${R}] = indices[${R}] * uniforms.sh - uniforms.phStart + j;
                `,S=`
              }
            `}return`
            ${e.registerUniforms(d).declareVariables(t,v)}

            ${e.mainStart()}
              ${e.guardAgainstOutOfBoundsWorkgroupSizes("uniforms.outputSize")}

              let indices = ${v.offsetToIndices("global_idx")};
              var xIndices = ${v.offsetToIndices("global_idx")};

              var value = ${b}(${u});
              var pad = 0;
              ${z}
              ${I}
              ${S}
              ${s}

              output[global_idx] = value;
            }`}else{if(y)throw new Error("Pooling with kernelShape.length > 2 is not supported for NHWC format.");let I=n.kernelShape.length,z=n.pads.length,S="";return c?S=`
                if (xIndices[j] >= uniforms.x_shape[j]) {
                  pad++;
                  isPad = true;
                  break;
                }
              }
              if (!isPad) {
                let x_val = x[${t.indicesToOffset("xIndices")}];
                ${i}
              }`:S=`
              }
              let x_val = x[${t.indicesToOffset("xIndices")}];
              ${i}
            `,`
            ${e.registerUniforms(d).declareVariables(t,v)}

            ${e.mainStart()}
              ${e.guardAgainstOutOfBoundsWorkgroupSizes("uniforms.outputSize")}
              let indices = ${v.offsetToIndices("global_idx")};
              var xIndices = ${v.offsetToIndices("global_idx")};

              var offsets: array<u32, ${I}>;

              var value = ${b}(${u});
              var pad = 0;
              var isPad = false;

              for (var i: u32 = 0u; i < uniforms.kernelSize; i++) {
                var offset = i;
                for (var j = 0u; j < ${I-1}u; j++) {
                  offsets[j] = offset / ${de("uniforms.kernelStrides","j",I)};
                  offset -= offsets[j] * ${de("uniforms.kernelStrides","j",I)};
                }
                offsets[${I-1}] = offset;

                isPad = false;
                for (var j = ${r-I}u; j < ${r}u; j++) {
                  xIndices[j] = indices[j] * ${de("uniforms.strides",`j - ${r-I}u`,I)}
                    + offsets[j - ${r-I}u] - ${de("uniforms.pads","j - 2u",z)};
                  ${S}
              }
              ${s}

              output[global_idx] = value;
            }`}},ps=e=>`${e.format};${e.ceilMode};${e.autoPad};${e.kernelShape.length}`,qp=e=>`${ps(e)};${e.countIncludePad}`,Wp=e=>`${ps(e)};${e.storageOrder};${e.dilations}`,cs=e=>({format:e.format,autoPad:["NOTSET","VALID","SAME_UPPER","SAME_LOWER"][e.auto_pad],ceilMode:e.ceil_mode,kernelShape:e.kernel_shape,strides:e.strides,pads:e.pads}),fs=(e,t,r,a)=>{let[n,i]=us(t,a,r),s=G("x",t.dataType,t.dims.length),u=s.type.value,d="value += x_val;",c="";n.countIncludePad?c+=`value /= ${u}(uniforms.kernelSize);`:c+=`value /= ${u}(i32(uniforms.kernelSize) - pad);`;let[m,g,y,b,v]=ls(i,n);m.push(...ce(t.dims,i));let I=["rank"];return{name:e,shaderCache:{hint:`${a.cacheKey};${y};${b};${v}`,inputDependencies:I},getRunData:()=>({outputs:[{dims:i,dataType:t.dataType}],dispatchGroup:{x:Math.ceil(q.size(i)/64)},programUniforms:m}),getShaderSource:z=>ds(z,s,t.dims.length,i.length,n,d,c,0,g,y,b,v)}},Dh=e=>{let t=e.count_include_pad!==0,r=cs(e);if(r.ceilMode!==0)throw new Error("ceil_mode output-shape is computed, but ceil_mode kernel execution (padding/divisor) is not yet implemented in the WebGPU AveragePool kernel");let a={countIncludePad:t,...r,cacheKey:""};return{...a,cacheKey:qp(a)}},Bh=(e,t)=>{Ia(e.inputs),e.compute(fs("AveragePool",e.inputs[0],!1,t))},ms={autoPad:"",ceilMode:0,countIncludePad:!1,kernelShape:[],strides:[],pads:[],storageOrder:0,dilations:[]},Mh=e=>{let t=e.format;return{format:t,...ms,cacheKey:t}},Nh=(e,t)=>{Ia(e.inputs),e.compute(fs("GlobalAveragePool",e.inputs[0],!0,t))},hs=(e,t,r,a)=>{let[n,i]=us(t,a,r),s=`
      value = max(x_val, value);
    `,u="",d=G("x",t.dataType,t.dims.length),c=["rank"],[m,g,y,b,v]=ls(i,n);return m.push(...ce(t.dims,i)),{name:e,shaderCache:{hint:`${a.cacheKey};${y};${b};${v}`,inputDependencies:c},getRunData:()=>({outputs:[{dims:i,dataType:t.dataType}],dispatchGroup:{x:Math.ceil(q.size(i)/64)},programUniforms:m}),getShaderSource:I=>ds(I,d,t.dims.length,i.length,n,s,u,t.dataType===10?-65504:-1e5,g,y,b,v)}},Ph=(e,t)=>{Ia(e.inputs),e.compute(hs("MaxPool",e.inputs[0],!1,t))},Uh=e=>{let t=e.storage_order,r=e.dilations,a=cs(e);if(t!==0)throw new Error("column major storage order is not yet supported for MaxPool");if(a.ceilMode!==0)throw new Error("ceil_mode output-shape is computed, but ceil_mode kernel execution (padding) is not yet implemented in the WebGPU MaxPool kernel");let n={storageOrder:t,dilations:r,...a,cacheKey:""};return{...n,cacheKey:Wp(n)}},Lh=e=>{let t=e.format;return{format:t,...ms,cacheKey:t}},Fh=(e,t)=>{Ia(e.inputs),e.compute(hs("GlobalMaxPool",e.inputs[0],!0,t))}}),i1=Z(()=>{"use strict";ge(),ve(),tt(),be(),Gp=(e,t)=>{if(e.length<2||e.length>3)throw new Error("DequantizeLinear requires 2 or 3 inputs.");if(e.length===3&&e[1].dims===e[2].dims)throw new Error("x-scale and x-zero-point must have the same shape.");if(e.length===3&&e[0].dataType!==e[2].dataType)throw new Error("x and x-zero-point must have the same data type.");if(e[1].dims.length!==0&&e[1].dims.length!==1&&e[1].dims.length!==e[0].dims.length)throw new Error("scale input must be a scalar, a 1D tensor, or have the same rank as the input tensor.");if(e.length>2){if(e[0].dataType!==e[2].dataType)throw new Error("x and x-zero-point must have the same data type.");if(e[1].dims.length!==e[2].dims.length)throw new Error("scale and zero-point inputs must have the same rank.");if(!e[1].dims.map((r,a)=>r===e[2].dims[a]).reduce((r,a)=>r&&a,!0))throw new Error("scale and zero-point inputs must have the same shape.")}if(t.blockSize>0){if(e[1].dims.length===0||e[1].dims.length===1&&e[1].dims[0]===1)throw new Error("blockSize must be set only for block quantization.");if(!e[1].dims.map((n,i)=>i===t.axis||n===e[0].dims[i]).reduce((n,i)=>n&&i,!0))throw new Error("For block qunatization, scale input shape to match the input shape except for the axis");if(e[1].dims.length!==e[0].dims.length)throw new Error("For block qunatization the scale input rank must be the same as the x rank.");let r=e[0].dims[t.axis],a=e[1].dims[t.axis];if(t.blockSize<Math.ceil(r/a)||t.blockSize>Math.ceil(r/(a-1)-1))throw new Error("blockSize must be with in the range [ceil(dI / Si), ceil(dI / (Si - 1) - 1)].")}},Vp=(e,t)=>{let r=q.normalizeAxis(t.axis,e[0].dims.length),a=e[0].dataType,n=a===3,i=e[0].dims,s=e[1].dataType,u=q.size(i),d=a===3||a===2,c=d?[Math.ceil(q.size(e[0].dims)/4)]:e[0].dims,m=e[1].dims,g=e.length>2?e[2]:void 0,y=g?d?[Math.ceil(q.size(g.dims)/4)]:g.dims:void 0,b=m.length===0||m.length===1&&m[0]===1,v=b===!1&&m.length===1,I=et(u),z=b&&(!d||I===4),S=z?I:1,k=z&&!d?I:1,R=G("input",d?12:a,c.length,k),C=G("scale",s,m.length),D=g?G("zero_point",d?12:a,y.length):void 0,M=ue("output",s,i.length,S),N=[R,C];D&&N.push(D);let T=[c,m];g&&T.push(y);let K=[{type:12,data:u/S},{type:12,data:r},{type:12,data:t.blockSize},...ce(...T,i)],X=oe=>{let ne=[{name:"output_size",type:"u32"},{name:"axis",type:"u32"},{name:"block_size",type:"u32"}];return`
      ${oe.registerUniforms(ne).declareVariables(...N,M)}
      ${oe.mainStart()}
          ${oe.guardAgainstOutOfBoundsWorkgroupSizes("uniforms.output_size")}
          let output_indices = ${M.offsetToIndices("global_idx")};

          // Set input x
          ${d?`
            let input = ${R.getByOffset("global_idx / 4")};
            let x_vec = ${n?"unpack4xI8(input)":"unpack4xU8(input)"};
            let x_value = ${S===1?"x_vec[global_idx % 4]":"x_vec"};`:`let x_value = ${R.getByOffset("global_idx")};`};

          // Set scale input
          ${b?`let scale_value= ${C.getByOffset("0")}`:v?`
            let scale_index = ${M.indicesGet("output_indices","uniforms.axis")};
            let scale_value= ${C.getByOffset("scale_index")};`:`
            var scale_indices: ${C.type.indices} = output_indices;
            let index = ${C.indicesGet("scale_indices","uniforms.axis")} / uniforms.block_size;
            ${C.indicesSet("scale_indices","uniforms.axis","index")};
            let scale_value= ${C.getByIndices("scale_indices")};`};

          // Set zero-point input
          ${D?b?d?`
                let zero_point_input = ${D.getByOffset("0")};
                let zero_point_vec =  ${n?"unpack4xI8(zero_point_input)":"unpack4xU8(zero_point_input)"};
                let zero_point_value= zero_point_vec[0]`:`let zero_point_value = ${D.getByOffset("0")}`:v?d?`
                let zero_point_index = ${M.indicesGet("output_indices","uniforms.axis")};
                let zero_point_input = ${D.getByOffset("zero_point_index / 4")};
                let zero_point_vec =  ${n?"unpack4xI8(zero_point_input)":"unpack4xU8(zero_point_input)"};
                let zero_point_value = zero_point_vec[zero_point_index % 4]`:`
                let zero_point_index = ${M.indicesGet("output_indices","uniforms.axis")};
                let zero_point_value = ${D.getByOffset("zero_point_index")};`:d?`
                let zero_point_offset = ${C.indicesToOffset("scale_indices")};
                let zero_point_input = ${D.getByOffset("zero_point_offset / 4")};
                let zero_point_vec = ${n?"unpack4xI8(zero_point_input)":"unpack4xU8(zero_point_input)"};
                let zero_point_value = zero_point_vec[zero_point_offset % 4];`:`let zero_point_value = ${D.getByIndices("scale_indices")};`:`let zero_point_value = ${d?n?"i32":"u32":R.type.value}(0);`};
      // Compute and write output
      ${M.setByOffset("global_idx",`${M.type.value}(x_value - zero_point_value) * scale_value`)};
      }`};return{name:"DequantizeLinear",shaderCache:{hint:t.cacheKey,inputDependencies:D?["rank","rank","rank"]:["rank","rank"]},getShaderSource:X,getRunData:()=>({outputs:[{dims:i,dataType:s}],dispatchGroup:{x:Math.ceil(u/S/64),y:1,z:1},programUniforms:K})}},qh=(e,t)=>{Gp(e.inputs,t),e.compute(Vp(e.inputs,t))},Wh=e=>Le({axis:e.axis,blockSize:e.blockSize})}),s1=Z(()=>{"use strict";xt(),ge(),be(),Hp=(e,t,r)=>{let a=e===t,n=e<t&&r<0,i=e>t&&r>0;if(a||n||i)throw new Error("Range these inputs' contents are invalid.")},jp=(e,t,r,a)=>{let n=Math.abs(Math.ceil((t-e)/r)),i=[n],s=n,u=[{type:12,data:s},{type:a,data:e},{type:a,data:r},...ce(i)],d=c=>{let m=ue("output",a,i.length),g=m.type.value,y=[{name:"outputSize",type:"u32"},{name:"start",type:g},{name:"delta",type:g}];return`
        ${c.registerUniforms(y).declareVariables(m)}
        ${c.mainStart()}
        ${c.guardAgainstOutOfBoundsWorkgroupSizes("uniforms.outputSize")}
        output[global_idx] = uniforms.start + ${g}(global_idx) * uniforms.delta;
      }`};return{name:"Range",shaderCache:{hint:`${a}`},getShaderSource:d,getRunData:()=>({outputs:[{dims:i,dataType:a}],dispatchGroup:{x:Math.ceil(s/64)},programUniforms:u})}},Gh=e=>{let t=0,r=0,a=0;e.inputs[0].dataType===6?(t=e.inputs[0].getInt32Array()[0],r=e.inputs[1].getInt32Array()[0],a=e.inputs[2].getInt32Array()[0]):e.inputs[0].dataType===1&&(t=e.inputs[0].getFloat32Array()[0],r=e.inputs[1].getFloat32Array()[0],a=e.inputs[2].getFloat32Array()[0]),Xe.webgpu.validateInputContent&&Hp(t,r,a),e.compute(jp(t,r,a,e.inputs[0].dataType),{inputs:[]})}}),o1=Z(()=>{"use strict";ge(),ve(),tt(),be(),Kp=(e,t,r,a)=>{if(e!=="none"&&a!=="i32"&&a!=="u32"&&a!=="f32")throw new Error(`Input ${a} is not supported with reduction ${e}.`);let n=`{
                var oldValue = 0;
                loop {
                  let newValueF32 =`,i=`;
                  let newValue = bitcast<i32>(newValueF32);
                  let res = atomicCompareExchangeWeak(&${t}, oldValue, newValue);
                  if res.exchanged {
                    break;
                  }
                  oldValue = res.old_value;
                }
              }`;switch(e){case"none":return`${t}=${r};`;case"add":return a==="i32"||a==="u32"?`atomicAdd(&${t}, bitcast<${a}>(${r}));`:`
              ${n}bitcast<${a}>(oldValue) + (${r})${i}`;case"max":return a==="i32"||a==="u32"?`atomicMax(&${t}, bitcast<${a}>(${r}));`:`
                ${n}max(bitcast<f32>(oldValue), (${r}))${i}`;case"min":return a==="i32"||a==="u32"?`atomicMin(&${t}, bitcast<${a}>(${r}));`:`${n}min(bitcast<${a}>(oldValue), (${r}))${i}`;case"mul":return`${n}(bitcast<${a}>(oldValue) * (${r}))${i}`;default:throw new Error(`Reduction ${e} is not supported.`)}},Zp=(e,t)=>{let r=e[0].dims,a=e[1].dims,n=r,i=1,s=Math.ceil(q.sizeToDimension(a,a.length-1)/i),u=a[a.length-1],d=q.sizeFromDimension(r,u),c=[{type:12,data:s},{type:12,data:u},{type:12,data:d},...ce(e[1].dims,e[2].dims,n)],m=g=>{let y=G("indices",e[1].dataType,e[1].dims.length),b=G("updates",e[2].dataType,e[2].dims.length,i),v=t.reduction!=="none"&&t.reduction!==""?_f("output",e[0].dataType,n.length):ue("output",e[0].dataType,n.length,i);return`
      ${g.registerUniform("output_size","u32").registerUniform("last_index_dimension","u32").registerUniform("num_updates_elements","u32").declareVariables(y,b,v)}
      ${g.mainStart()}
        ${g.guardAgainstOutOfBoundsWorkgroupSizes("uniforms.output_size")}
  var data_offset = 0u;
  let indices_start = uniforms.last_index_dimension * global_idx;
  let indices_end = indices_start + uniforms.last_index_dimension;
  for (var i = indices_start; i < indices_end; i++) {
    var index = i32(indices[i].x);
    ${e[0].dims.length===1?`
    let element_count_dim = uniforms.output_strides;
    let dim_value = uniforms.output_shape;`:`
    let element_count_dim = uniforms.output_strides[i - indices_start];
    let dim_value = uniforms.output_shape[i - indices_start];`}
    if (index >= 0) {
      if (index >= i32(dim_value)) {
        index = i32(dim_value - 1);
      }
    } else {
      if (index < -i32(dim_value)) {
        index = 0;
      } else {
        index += i32(dim_value);
      }
    }
    data_offset += u32((u32(index) * element_count_dim));
  }

  for (var i = 0u; i < uniforms.num_updates_elements; i++) {
    let value = updates[uniforms.num_updates_elements * global_idx + i];
    ${Kp(t.reduction,"output[data_offset + i]","value",v.type.value)}
  }

      }`};return{name:"ScatterND",shaderCache:{hint:`${t.cacheKey}_${t.reduction}`,inputDependencies:["rank","rank"]},getRunData:()=>({outputs:[{dims:n,dataType:e[0].dataType}],dispatchGroup:{x:Math.ceil(s/64)},programUniforms:c}),getShaderSource:m}},Vh=e=>Le({reduction:e.reduction}),Hh=(e,t)=>{e.compute(Zp(e.inputs,t),{inputs:[e.inputs[1],e.inputs[2]],outputs:[]})}}),u1=Z(()=>{"use strict";ge(),ve(),tt(),be(),Yp=(e,t)=>{if(e.every(r=>r>0||(()=>{throw new Error("Resize requires scales input values to be positive")})),e.length>0){if(t.mode==="linear"){if(!(e.length===2||e.length===3||e.length===4&&e[0]===1&&e[1]===1||e.length===4&&e[0]===1&&e[3]===1||e.length===5&&e[0]===1&&e[1]===1))throw new Error(`For linear mode, Resize requires scales to be 2D, 3D, 4D with either two outermost or one innermost and
            one outermost scale values equal to 1, or 5D with two outermost scale values equal to 1`)}else if(t.mode==="cubic"&&!(e.length===2||e.length===4&&e[0]===1&&e[1]===1||e.length===4&&e[0]===1&&e[3]===1))throw new Error("Resize requires scales input size to be 2 or 4 for cubic mode")}},Xp=(e,t,r)=>{t.every(n=>n>=0&&n<r||(()=>{throw new Error("Resize requires axes input values to be positive and less than rank")}));let a=new Array(r).fill(1);return t.forEach((n,i)=>a[n]=e[i]),a},Qp=(e,t,r,a,n,i)=>{let[s,u,d]=r>10?[1,2,3]:[-1,e.length>1?1:-1,-1],c=e[0].dims.length;if(s>0&&e.length>s&&e[s].dims.length>0)e[s].getFloat32Array().forEach(m=>i.push(m));else if(t.coordinateTransformMode==="tf_crop_and_resize")throw new Error("Resize requires RoI input to be specified when coordinateTransformMode is tfCropAndResize");if(u>0&&e.length>u&&e[u].dims.length===1&&e[u].dims[0]>0){if(e[u].getFloat32Array().forEach(m=>a.push(m)),a.length!==0&&a.length!==c&&r>=18&&a.length!==t.axes.length)throw new Error("Resize requires scales input size to be same as input rank or axes size for opset 18 and up");Yp(a,t),t.axes.length>0&&Xp(a,t.axes,c).forEach((m,g)=>a[g]=m)}if(d>0&&e.length>d&&e[d].dims.length===1&&e[d].dims[0]>0&&(e[d].getBigInt64Array().forEach(m=>n.push(Number(m))),n.length!==0&&n.length!==c&&r>=18&&n.length!==t.axes.length))throw new Error("Resize requires sizes input size to be same as input rank or axes size for opset 18 and up");if(t.axes.length>0){if(a.length!==0&&a.length!==t.axes.length)throw new Error('Resize requires "scales" input size to be of axes rank when axes attributes is specified');if(n.length!==0&&n.length!==t.axes.length)throw new Error('Resize requires "sizes" input size to be of rank axes rank when axes attributes is specified')}if(typeof a<"u"&&typeof n<"u"&&a.length>0&&n.length>c)throw new Error("Resize requires only of scales or sizes to be specified")},gs=(e,t,r,a)=>`
  // The whole part and the fractional part are calculated separately due to inaccuracy of floating
  // point division. As an example, f32(21) / f32(7) may evaluate to 2.99... instead of 3, causing an
  // offset-by-one error later in floor().
  let big = (${e}) * (${t});
  let whole = ${a}(big / (${r}));
  let fract = ${a}(big % (${r})) / ${a}(${r});
  return whole + fract;
`,Jp=(e,t)=>`fn getOriginalCoordinateFromResizedCoordinate(xResized: u32, xScale: f32, lengthResized: u32,
     lengthOriginal: u32, roiStart: f32, roiEnd: f32) -> ${t} { `+(()=>{switch(e){case"asymmetric":return`
          if (xScale < 1.0 || floor(xScale) != xScale) {
            return ${t}(xResized) / ${t}(xScale);
          } else {
            ${gs("xResized","lengthOriginal","lengthResized",t)}
          }
        `;case"pytorch_half_pixel":return`if (lengthResized > 1) {
                    return (${t}(xResized) + 0.5) / ${t}(xScale) - 0.5;
                  } else {
                    return 0.0;
                  }`;case"tf_half_pixel_for_nn":return`return (${t}(xResized) + 0.5) / ${t}(xScale);`;case"align_corners":return`if (lengthResized == 1) {
                    return 0.0;
                  } else {
                    ${gs("xResized","lengthOriginal - 1","lengthResized - 1",t)}
                  }`;case"tf_crop_and_resize":return`if (lengthResized > 1) {
                    return ${t}(roiStart) * ${t}(lengthOriginal - 1) +
                        (${t}(xResized) * ${t}(roiEnd - roiStart) * ${t}(lengthOriginal - 1)) /
                        ${t}(lengthResized - 1);
                  } else {
                    return 0.5 * ${t}(roiStart + roiEnd) * ${t}(lengthOriginal - 1);
                  }`;case"half_pixel_symmetric":return`const outputWidth = ${t}xScale * ${t}(lengthResized);
                  const adjustment = ${t}(lengthResized) / outputWidth;
                  const center = ${t}(lengthOriginal) / 2;
                  const offset = center * (1 - adjustment);
                  return offset + ((${t}(xResized) + 0.5) / ${t}(xScale)) - 0.5;`;case"half_pixel":return`return ((${t}(xResized) + 0.5) / ${t}(xScale)) - 0.5;`;default:throw new Error(`Coordinate transform mode ${e} is not supported`)}})()+"}",ec=(e,t,r)=>`fn getNearestPixelFromOriginal(xOriginal: ${r}, isDownSample: bool) -> ${r} {`+(()=>{switch(e){case"round_prefer_ceil":return"if (fract(xOriginal) == 0.5) {             return ceil(xOriginal);           } else {             return round(xOriginal);           }";case"floor":return"return floor(xOriginal);";case"ceil":return"return ceil(xOriginal);";case"round_prefer_floor":return"if (fract(xOriginal) == 0.5) {                     return floor(xOriginal);                   } else {                     return round(xOriginal);                   }";default:if(t<11)return"if (isDownSample)                     {                       return ceil(xOriginal);                     } else {                       return xOriginal;                     }";throw new Error(`Nearest mode ${e} is not supported`)}})()+"}",tc=(e,t,r)=>{let a=new Array(r).fill(0).concat(new Array(r).fill(1)),n=e.length===0?a:e.slice();return t.length>0?(t.forEach((i,s)=>{a[i]=n[s],a[s+r]=n[t.length+s]}),a):n},rc=(e,t,r,a)=>{let n=[];if(r.length>0)if(a.length>0){if(e.forEach(i=>n.push(i)),Math.max(...a)>e.length)throw new Error("axes is out of bound");a.forEach((i,s)=>n[i]=r[s])}else r.forEach(i=>n.push(i));else{if(t.length===0)throw new Error("Resize requires either scales or sizes.");n=e.map((i,s)=>Math.round(i*t[s]))}return n},ac=(e,t,r)=>{let a=(()=>{switch(r.keepAspectRatioPolicy){case"not_larger":return r.axes.length>0?Math.min(...r.axes.map(i=>t[i]),Number.MAX_VALUE):Math.min(...t,Number.MAX_VALUE);case"not_smaller":return r.axes.length>0?Math.max(...r.axes.map(i=>t[i]),Number.MIN_VALUE):Math.max(...t,Number.MIN_VALUE);default:throw new Error(`Keep aspect ratio policy ${r.keepAspectRatioPolicy} is not supported`)}})();t.fill(1,0,t.length);let n=e.slice();return r.axes.length>0?(r.axes.forEach(i=>t[i]=a),r.axes.forEach(i=>n[i]=Math.round(e[i]*t[i]))):(t.fill(a,0,t.length),n.forEach((i,s)=>n[s]=Math.round(i*t[s]))),n},nc=(e,t,r,a,n)=>`
    fn calculateOriginalIndicesFromOutputIndices(output_indices: ${e.type.indices}) -> array<${e.type.value}, ${r.length}> {
      var original_indices: array<${e.type.value}, ${r.length}>;
      for (var i:u32 = 0; i < ${r.length}; i++) {
        var output_index = ${e.indicesGet("output_indices","i")};
        var scale = ${de("uniforms.scales","i",a)};
        var roi_low = ${de("uniforms.roi","i",n)};
        var roi_hi = ${de("uniforms.roi",`i + ${t.length}`,n)};
        if (scale == 1.0) {
          original_indices[i] = ${e.type.value}(output_index);
        } else {
          var input_shape_i = ${de("uniforms.input_shape","i",t.length)};
          var output_shape_i = ${de("uniforms.output_shape","i",r.length)};
          original_indices[i] = getOriginalCoordinateFromResizedCoordinate(output_index, scale, output_shape_i,
                                                                           input_shape_i, roi_low, roi_hi);
        }
      }
      return original_indices;
    }`,ic=(e,t,r,a,n,i,s)=>`
    fn calculateInputIndicesFromOutputIndices(output_indices: ${t.type.indices}) -> ${e.type.indices} {
      var input_indices: ${e.type.indices};
      for (var i:u32 = 0; i < ${a.length}; i++) {
        var output_index = ${t.indicesGet("output_indices","i")};
        var input_index: u32;
        var scale = ${de("uniforms.scales","i",n)};
        if (scale == 1.0) {
          input_index = output_index;
        } else {
          var roi_low = ${de("uniforms.roi","i",i)};
          var roi_hi = ${de("uniforms.roi",`i + ${r.length}`,i)};
          var input_shape_i = ${de("uniforms.input_shape","i",r.length)};
          var output_shape_i = ${de("uniforms.output_shape","i",a.length)};
          var original_idx = getOriginalCoordinateFromResizedCoordinate(output_index, scale, output_shape_i,
                                                                        input_shape_i, roi_low, roi_hi);
          if (!${s} || (original_idx >= 0 && original_idx < ${t.type.value}(input_shape_i))) {
            if (original_idx < 0) {
              input_index = 0;
            } else if (original_idx > ${t.type.value}(input_shape_i - 1)) {
              input_index = input_shape_i - 1;
            } else {
              input_index = u32(getNearestPixelFromOriginal(original_idx, scale < 1));
            }
          } else {
            input_index = u32(original_idx);
          }
        }
        ${e.indicesSet("input_indices","i","input_index")}
      }
      return input_indices;
    }`,sc=(e,t)=>`
    fn checkInputIndices(input_indices: ${e.type.indices}) -> bool {
      for (var i:u32 = 0; i < ${t.length}; i++) {
        var input_index = ${e.indicesGet("input_indices","i")};
        if (input_index < 0 || input_index >= ${de("uniforms.input_shape","i",t.length)}) {
          return false;
        }
      }
      return true;
    }`,_s=(e,t,r,a)=>e.rank>a?`
    ${e.indicesSet("input_indices",t,"channel")};
    ${e.indicesSet("input_indices",r,"batch")};
`:"",oc=(e,t,r,a,n)=>{let[i,s,u,d]=r.length===2?[-1,0,1,-1]:[0,2,3,1],c=e.type.value;return`
    fn getInputValue(batch: u32, channel: u32, row: u32, col: u32) -> ${c} {
      var input_indices: ${e.type.indices};
      ${e.indicesSet("input_indices",s,`max(0, min(row, ${r[s]} - 1))`)};
      ${e.indicesSet("input_indices",u,`max(0, min(col, ${r[u]} - 1))`)};
      ${_s(e,d,i,2)}
      return ${e.getByIndices("input_indices")};
    }

    fn bilinearInterpolation(output_indices: ${t.type.indices}) -> ${c} {
      var originalIndices = calculateOriginalIndicesFromOutputIndices(output_indices);
      var row:${c} = originalIndices[${s}];
      var col:${c} = originalIndices[${u}];
      ${a?`if (row < 0 || row > (${r[s]} - 1) || col < 0 || col > (${r[u]} - 1)) {
        return ${n};
      }`:""};
      row = max(0, min(row, ${r[s]} - 1));
      col = max(0, min(col, ${r[u]} - 1));
      var row1: u32 = u32(row);
      var col1: u32 = u32(col);
      var row2: u32 = u32(row + 1);
      var col2: u32 = u32(col + 1);
      var channel: u32 = ${r.length>2?`u32(originalIndices[${d}])`:"0"};
      var batch: u32 =  ${r.length>2?`u32(originalIndices[${i}])`:"0"};
      var x11: ${c} = getInputValue(batch, channel, row1, col1);
      var x12: ${c} = getInputValue(batch, channel, row1, col2);
      var x21: ${c} = getInputValue(batch, channel, row2, col1);
      var x22: ${c} = getInputValue(batch, channel, row2, col2);
      var dx1: ${c} = abs(row - ${c}(row1));
      var dx2: ${c} = abs(${c}(row2) - row);
      var dy1: ${c} = abs(col - ${c}(col1));
      var dy2: ${c} = abs(${c}(col2) - col);
      if (row1 == row2) {
        dx1 = 0.5;
        dx2 = 0.5;
      }
      if (col1 == col2) {
        dy1 = 0.5;
        dy2 = 0.5;
      }
      return (x11 * dx2 * dy2 + x12 * dx2 * dy1 + x21 * dx1 * dy2 + x22 * dx1 * dy1);
    }`},uc=(e,t,r,a,n,i,s,u,d,c)=>{let m=r.length===2,g=!0,[y,b]=m?[0,1]:g?[2,3]:[1,2],v=e.type.value,I=z=>{let S=z===y?"row":"col";return`
      fn ${S}CubicInterpolation(input_indices: ${e.type.indices}, output_indices: ${t.type.indices}) -> ${v} {
        var output_index = ${t.indicesGet("output_indices",z)};
        var originalIdx: ${v} = getOriginalCoordinateFromResizedCoordinate(output_index, ${n[z]},
        ${a[z]}, ${r[z]}, ${i[z]}, ${i[z]} + ${r.length});
        var fractOriginalIdx: ${v} = originalIdx - floor(originalIdx);
        var coefs = getCubicInterpolationCoefs(fractOriginalIdx);

        if (${u} && (originalIdx < 0 || originalIdx > (${r[z]} - 1))) {
          return ${d};
        }
        var data: array<${v}, 4> = array<${v}, 4>(0.0, 0.0, 0.0, 0.0);
        for (var i: i32 = -1; i < 3; i++) {
          var ${S}: ${v} = originalIdx + ${v}(i);
          if (${S} < 0 || ${S} >= ${r[z]}) {
            ${c?`coefs[i + 1] = 0.0;
                        continue;`:u?`return ${d};`:`${S} = max(0, min(${S}, ${r[z]} - 1));`};
          }
        var input_indices_copy: ${e.type.indices} = input_indices;
          ${e.indicesSet("input_indices_copy",z,`u32(${S})`)};
          data[i + 1] = ${z===y?e.getByIndices("input_indices_copy"):"rowCubicInterpolation(input_indices_copy, output_indices)"};
        }
        return cubicInterpolation1D(data, coefs);
      }`};return`
    ${I(y)};
    ${I(b)};
  fn getCubicInterpolationCoefs(s: ${v}) -> array<${v}, 4> {
    var absS = abs(s);
    var coeffs: array<${v}, 4> = array<${v}, 4>(0.0, 0.0, 0.0, 0.0);
    var oneMinusAbsS: ${v} = 1.0 - absS;
    var twoMinusAbsS: ${v} = 2.0 - absS;
    var onePlusAbsS: ${v} = 1.0 + absS;
    coeffs[0] = ((${s} * onePlusAbsS - 5 * ${s}) * onePlusAbsS + 8 * ${s}) * onePlusAbsS - 4 * ${s};
    coeffs[1] = ((${s} + 2) * absS - (${s} + 3)) * absS * absS + 1;
    coeffs[2] = ((${s} + 2) * oneMinusAbsS - (${s} + 3)) * oneMinusAbsS * oneMinusAbsS + 1;
    coeffs[3] = ((${s} * twoMinusAbsS - 5 * ${s}) * twoMinusAbsS + 8 * ${s}) * twoMinusAbsS - 4 * ${s};
    return coeffs;
  }

  fn cubicInterpolation1D(x: array<${v}, 4>, coefs: array<${v}, 4>) -> ${v} {
    var coefsSum: ${v} = coefs[0] + coefs[1] + coefs[2] + coefs[3];
    return (x[0] * coefs[0] + x[1] * coefs[1]+ x[2] * coefs[2]+ x[3] * coefs[3]) / coefsSum;
  }

  fn bicubicInterpolation(output_indices: ${t.type.indices}) -> ${v} {
    var input_indices: ${e.type.indices} = output_indices;
    return colCubicInterpolation(input_indices, output_indices);
  }
    `},lc=(e,t,r,a,n)=>{let[i,s,u,d,c]=r.length===3?[-1,0,1,2,-1]:[0,2,3,4,1],m=e.type.value;return`
    fn getInputValue(batch: u32, channel: u32, depth:u32, height: u32, width: u32) -> ${m} {
      var input_indices: ${e.type.indices};
      ${e.indicesSet("input_indices",s,`max(0, min(depth, ${r[s]} - 1))`)};
      ${e.indicesSet("input_indices",u,`max(0, min(height, ${r[u]} - 1))`)};
      ${e.indicesSet("input_indices",d,`max(0, min(width, ${r[d]} - 1))`)};
      ${_s(e,c,i,3)}
      return ${e.getByIndices("input_indices")};
    }

    fn trilinearInterpolation(output_indices: ${t.type.indices}) -> ${m} {
      var originalIndices = calculateOriginalIndicesFromOutputIndices(output_indices);
      var depth:${m} = originalIndices[${s}];
      var height:${m} = originalIndices[${u}];
      var width:${m} = originalIndices[${d}];
      ${a?`if (depth < 0 || depth > (${r[s]} - 1) || height < 0 || height > (${r[u]} - 1) || width < 0 || (width > ${r[d]} - 1)) {
      return ${n};
        }`:""};

    depth = max(0, min(depth, ${r[s]} - 1));
      height = max(0, min(height, ${r[u]} - 1));
      width = max(0, min(width, ${r[d]} - 1));
      var depth1: u32 = u32(depth);
      var height1: u32 = u32(height);
      var width1: u32 = u32(width);
      var depth2: u32 = u32(depth + 1);
      var height2: u32 = u32(height + 1);
      var width2: u32 = u32(width + 1);
      var channel: u32 = ${r.length>3?`u32(originalIndices[${c}])`:"0"};
      var batch: u32 =  ${r.length>3?`u32(originalIndices[${i}])`:"0"};

      var x111: ${m} = getInputValue(batch, channel, depth1, height1, width1);
      var x112: ${m} = getInputValue(batch, channel, depth1, height1, width2);
      var x121: ${m} = getInputValue(batch, channel, depth1, height2, width1);
      var x122: ${m} = getInputValue(batch, channel, depth1, height2, width2);
      var x211: ${m} = getInputValue(batch, channel, depth2, height1, width1);
      var x212: ${m} = getInputValue(batch, channel, depth2, height1, width2);
      var x221: ${m} = getInputValue(batch, channel, depth2, height2, width1);
      var x222: ${m} = getInputValue(batch, channel, depth2, height2, width2);
      var dx1: ${m} = abs(depth - ${m}(depth1));
      var dx2: ${m} = abs(${m}(depth2) - depth);
      var dy1: ${m} = abs(height - ${m}(height1));
      var dy2: ${m} = abs(${m}(height2) - height);
      var dz1: ${m} = abs(width - ${m}(width1));
      var dz2: ${m} = abs(${m}(width2) - width);
      if (depth1 == depth2) {
        dx1 = 0.5;
        dx2 = 0.5;
      }
      if (height1 == height2) {
        dy1 = 0.5;
        dy2 = 0.5;
      }
      if (width1 == width2) {
        dz1 = 0.5;
        dz2 = 0.5;
      }
      return (x111 * dx2 * dy2 * dz2 + x112 * dx2 * dy2 * dz1 + x121 * dx2 * dy1 *dz2 + x122 * dx2 * dy1 * dz1 +
              x211 * dx1 * dy2 * dz2 + x212 * dx1 * dy2 * dz1 + x221 * dx1 * dy1 *dz2 + x222 * dx1 * dy1 * dz1);
    }`},dc=(e,t,r,a,n,i)=>{let s=e.dims,u=tc(i,t.axes,s.length),d=rc(s,a,n,t.axes),c=a.slice();a.length===0&&(c=s.map((k,R)=>k===0?1:d[R]/k),t.keepAspectRatioPolicy!=="stretch"&&(d=ac(s,c,t)));let m=ue("output",e.dataType,d.length),g=G("input",e.dataType,s.length),y=q.size(d),b=s.length===d.length&&s.every((k,R)=>k===d[R]),v=t.coordinateTransformMode==="tf_crop_and_resize",I=t.extrapolationValue,z=g.type.value,S=k=>`
      ${b?"":`
      ${Jp(t.coordinateTransformMode,z)};
      ${(()=>{switch(t.mode){case"nearest":return`
              ${sc(g,s)};
              ${ec(t.nearestMode,r,z)};
              ${ic(g,m,s,d,c.length,u.length,v)};
              `;case"linear":return`
              ${nc(m,s,d,c.length,u.length)};
              ${(()=>{if(s.length===2||s.length===4)return`${oc(g,m,s,v,I)}`;if(s.length===3||s.length===5)return`${lc(g,m,s,v,I)}`;throw Error("Linear mode only supports input dims 2, 3, 4 and 5 are supported in linear mode.")})()};
            `;case"cubic":return`
            ${(()=>{if(s.length===2||s.length===4)return`${uc(g,m,s,d,c,u,t.cubicCoeffA,v,t.extrapolationValue,t.excludeOutside)}`;throw Error("Cubic mode only supports input dims 2 and 4 are supported in linear mode.")})()};
            `;default:throw Error("Invalid resize mode")}})()};
      `}
      ${k.registerUniform("output_size","u32").registerUniform("scales","f32",c.length).registerUniform("roi","f32",u.length).declareVariables(g,m)}
      ${k.mainStart()}
        ${k.guardAgainstOutOfBoundsWorkgroupSizes("uniforms.output_size")}
        ${b?"output[global_idx] = input[global_idx];":`
        let output_indices = ${m.offsetToIndices("global_idx")};
        var input_indices: ${g.type.indices};
        ${(()=>{switch(t.mode){case"nearest":return`input_indices = calculateInputIndicesFromOutputIndices(output_indices);
                if (checkInputIndices(input_indices)) {
                  output[global_idx] = ${g.getByIndices("input_indices")};
                } else {
                  output[global_idx] = ${t.extrapolationValue};
                }`;case"linear":return`output[global_idx] = ${s.length===2||s.length===4?"bilinearInterpolation":"trilinearInterpolation"}(output_indices);`;case"cubic":return"output[global_idx] = bicubicInterpolation(output_indices);";default:throw Error(`Unsupported resize mode: ${t.mode}`)}})()};
`}
      }`;return{name:"Resize",shaderCache:{hint:`${t.cacheKey}|${r}|${c.length>0?t.mode==="cubic"?c:c.length:""}|${n.length>0?n:""}|${u.length>0?u:""}|${b}|${t.mode==="nearest"?s.length:s}`,inputDependencies:["rank"]},getShaderSource:S,getRunData:()=>({outputs:[{dims:d,dataType:e.dataType}],dispatchGroup:{x:Math.ceil(y/64)},programUniforms:[{type:12,data:y},{type:1,data:c},{type:1,data:u},...ce(s,d)]})}},pc=e=>{let t=e.customDataBuffer;return new Uint32Array(t.buffer,t.byteOffset,1)[0]},jh=(e,t)=>{let r=[],a=[],n=[],i=pc(e);if(t.antialias!==0)throw Error("Only default value (0) for Antialias attribute is supported");Qp(e.inputs,t,i,r,a,n),e.compute(dc(e.inputs[0],t,i,r,a,n),{inputs:[0]})},Kh=e=>{let t=e.antialias,r=e.axes,a=e.coordinateTransformMode,n=e.cubicCoeffA,i=e.excludeOutside!==0,s=e.extrapolationValue,u=e.keepAspectRatioPolicy,d=e.mode,c=e.nearestMode===""?"simple":e.nearestMode;return Le({antialias:t,axes:r,coordinateTransformMode:a,cubicCoeffA:n,excludeOutside:i,extrapolationValue:s,keepAspectRatioPolicy:u,mode:d,nearestMode:c})}}),l1=Z(()=>{"use strict";ge(),ve(),be(),cc=e=>{if(!e||e.length<3)throw new Error("layerNorm requires at least 3 inputs.");let t=e[0],r=e[1],a=e[2];if(t.dataType!==r.dataType||t.dataType!==a.dataType)throw new Error("All inputs must have the same data type");if(t.dims.length!==3&&t.dims.length!==2)throw new Error("Input must be 2D or 3D");if(r.dims.length!==3&&r.dims.length!==2)throw new Error("Skip must be 2D or 3D");let n=t.dims[t.dims.length-1],i=t.dims[t.dims.length-2];if(r.dims[r.dims.length-1]!==n)throw new Error("Skip must have the same hidden size as input");if(r.dims[r.dims.length-2]!==i)throw new Error("Skip must have the same sequence length as input");if(a.dims.length!==1)throw new Error("Gamma must be 1D");if(a.dims[a.dims.length-1]!==n)throw new Error("Gamma must have the same hidden size as input");if(e.length>3){let s=e[3];if(s.dims.length!==1)throw new Error("Beta must be 1D");if(s.dims[s.dims.length-1]!==n)throw new Error("Beta must have the same hidden size as input")}if(e.length>4){let s=e[4];if(s.dims.length!==1)throw new Error("Bias must be 1D");if(s.dims[s.dims.length-1]!==n)throw new Error("Bias must have the same hidden size as input")}},fc=(e,t,r,a)=>{let n=t.simplified,i=e[0].dims,s=q.size(i),u=i,d=s,c=i.slice(-1)[0],m=a?i.slice(0,-1).concat(1):[],g=!n&&e.length>3,y=e.length>4,b=a&&r>1,v=a&&r>2,I=r>3,z=64,S=et(c),k=[{type:12,data:d},{type:12,data:S},{type:12,data:c},{type:1,data:t.epsilon}],R=D=>{let M=[{name:"output_size",type:"u32"},{name:"components",type:"u32"},{name:"hidden_size",type:"u32"},{name:"epsilon",type:"f32"}],N=[G("x",e[0].dataType,e[0].dims,S),G("skip",e[1].dataType,e[1].dims,S),G("gamma",e[2].dataType,e[2].dims,S)];g&&N.push(G("beta",e[3].dataType,e[3].dims,S)),y&&N.push(G("bias",e[4].dataType,e[4].dims,S)),N.push(ue("output",e[0].dataType,u,S)),b&&N.push(ue("mean_output",1,m)),v&&N.push(ue("inv_std_output",1,m)),I&&N.push(ue("input_skip_bias_sum",e[0].dataType,u,S));let T=st(e[0].dataType),K=st(1,S);return`

      ${D.registerUniforms(M).declareVariables(...N)}
      var<workgroup> sum_shared : array<${K}, ${z}>;
      var<workgroup> sum_squared_shared : array<${K}, ${z}>;

      ${D.mainStart([z,1,1])}
        let ix = local_id.x;
        let iy = global_id.x / ${z};

        let hidden_size_vectorized: u32 = uniforms.hidden_size / uniforms.components;
        var stride = hidden_size_vectorized / ${z};
        let offset = ix * stride + iy * hidden_size_vectorized;
        let offset1d = stride * ix;
        if (ix == ${z-1}) {
          stride = hidden_size_vectorized - stride * ix;
        }
        for (var i: u32 = 0; i < stride; i++) {
          let skip_value = skip[offset + i];
          let bias_value = ${y?"bias[offset1d + i]":T+"(0.0)"};
          let input_value = x[offset + i];
          let value = input_value + skip_value + bias_value;
          ${I?"input_skip_bias_sum[offset + i] = value;":""}
          output[offset + i] = value;
          let f32_value = ${Jr(T,S,"value")};
          sum_shared[ix] += f32_value;
          sum_squared_shared[ix] += f32_value * f32_value;
        }
        workgroupBarrier();

        var reduce_size : u32 = ${z};
        for (var curr_size = reduce_size >> 1;  curr_size > 0; curr_size = reduce_size >> 1) {
          reduce_size = curr_size + (reduce_size & 1);
          if (ix < curr_size) {
            sum_shared[ix] += sum_shared[ix + reduce_size];
            sum_squared_shared[ix] += sum_squared_shared[ix + reduce_size];
          }
          workgroupBarrier();
        }

        let sum = sum_shared[0];
        let square_sum = sum_squared_shared[0];
        let mean = ${hr("sum",S)} / f32(uniforms.hidden_size);
        let inv_std_dev = inverseSqrt(${hr("square_sum",S)} / f32(uniforms.hidden_size) ${n?"":"- mean * mean"} + uniforms.epsilon);
        ${b?"mean_output[global_idx] = mean;":""}
        ${v?"inv_std_output[global_idx] = inv_std_dev;":""}

        for (var i: u32 = 0; i < stride; i++) {
          output[offset + i] = (output[offset + i] ${n?"":`- ${T}(mean)`}) *
            ${T}(inv_std_dev) * gamma[offset1d + i]
            ${g?"+ beta[offset1d + i]":""};
        }
      }`},C=[{dims:u,dataType:e[0].dataType}];return r>1&&C.push({dims:m,dataType:1}),r>2&&C.push({dims:m,dataType:1}),r>3&&C.push({dims:i,dataType:e[0].dataType}),{name:"SkipLayerNormalization",shaderCache:{hint:`${S};${b};${v};${I}`,inputDependencies:e.map((D,M)=>"type")},getShaderSource:R,getRunData:()=>({outputs:C,dispatchGroup:{x:Math.ceil(d/c)},programUniforms:k})}},Zh=(e,t)=>{cc(e.inputs);let r=[0];e.outputCount>1&&r.push(-3),e.outputCount>2&&r.push(-3),e.outputCount>3&&r.push(3),e.compute(fc(e.inputs,t,e.outputCount,!1),{outputs:r})}}),d1=Z(()=>{"use strict";ge(),ve(),tt(),be(),mc=(e,t)=>{if(!e||e.length<1)throw new Error("too few inputs");if(t.axes.length!==0){if(t.axes.length!==t.starts.length||t.axes.length!==t.ends.length)throw new Error("axes, starts and ends must have the same length")}else if(t.starts.length!==t.ends.length)throw new Error("starts and ends must have the same length");e.slice(1).forEach((r,a)=>{if(e[a+1].dataType!==6&&e[a+1].dataType!==7)throw new Error(`Input ${a} must be an array of int32 or int64`)})},za=(e,t)=>{let r=[];if(e.length>t)if(e[t].dataType===7)e[t].getBigInt64Array().forEach(a=>r.push(Number(a)));else if(e[t].dataType===6)e[t].getInt32Array().forEach(a=>r.push(Number(a)));else throw new Error(`Input ${t} must be an array of int32 or int64`);return r},hc=(e,t)=>{if(e.length>1){let r=za(e,1),a=za(e,2),n=za(e,3);return n.length===0&&(n=[...Array(e[0].dims.length).keys()]),Le({starts:r,ends:a,axes:n})}else return t},ys=(e,t,r,a,n)=>{let i=e;return e<0&&(i+=r[a[t]]),n[t]<0?Math.max(0,Math.min(i,r[a[t]]-1)):Math.max(0,Math.min(i,r[a[t]]))},gc=(e,t,r)=>`fn calculateInputIndices(output_indices: ${t.type.indices}) -> ${e.type.indices} {
          var input_indices: ${e.type.indices};
          var carry = 0u;
          for (var i = ${r.length-1}; i >= 0; i--) {
            let input_shape_i = ${de("uniforms.input_shape","i",r.length)};
            let steps_i = ${de("uniforms.steps","i",r.length)};
            let signs_i = ${de("uniforms.signs","i",r.length)};
            let starts_i = ${de("uniforms.starts","i",r.length)};
            var output_index = ${t.indicesGet("output_indices","i")};
            var input_index = output_index * steps_i + starts_i + carry;
            carry = input_index / input_shape_i;
            input_index = input_index % input_shape_i;
            if (signs_i < 0) {
              input_index = input_shape_i - input_index - 1u + starts_i;
            }
            ${e.indicesSet("input_indices","i","input_index")};
          }
          return input_indices;
      }`,_c=(e,t)=>{let r=e[0].dims,a=q.size(r),n=t.axes.length>0?q.normalizeAxes(t.axes,r.length):[...Array(r.length).keys()],i=za(e,4);i.forEach(S=>S!==0||(()=>{throw new Error("step cannot be 0")})),i.length===0&&(i=Array(n.length).fill(1));let s=t.starts.map((S,k)=>ys(S,k,r,n,i)),u=t.ends.map((S,k)=>ys(S,k,r,n,i));if(n.length!==s.length||n.length!==u.length)throw new Error("start, ends and axes should have the same number of elements");if(n.length!==r.length)for(let S=0;S<r.length;++S)n.includes(S)||(s.splice(S,0,0),u.splice(S,0,r[S]),i.splice(S,0,1));let d=i.map(S=>Math.sign(S));i.forEach((S,k,R)=>{if(S<0){let C=(u[k]-s[k])/S,D=s[k],M=D+C*i[k];s[k]=M,u[k]=D,R[k]=-S}});let c=r.slice(0);n.forEach((S,k)=>{c[S]=Math.ceil((u[S]-s[S])/i[S])});let m={dims:c,dataType:e[0].dataType},g=ue("output",e[0].dataType,c.length),y=G("input",e[0].dataType,e[0].dims.length),b=q.size(c),v=[{name:"outputSize",type:"u32"},{name:"starts",type:"u32",length:s.length},{name:"signs",type:"i32",length:d.length},{name:"steps",type:"u32",length:i.length}],I=[{type:12,data:b},{type:12,data:s},{type:6,data:d},{type:12,data:i},...ce(e[0].dims,c)],z=S=>`
      ${S.registerUniforms(v).declareVariables(y,g)}
        ${gc(y,g,r)}
        ${S.mainStart()}
          ${S.guardAgainstOutOfBoundsWorkgroupSizes("uniforms.outputSize")}
          let output_indices = ${g.offsetToIndices("global_idx")};
          let input_indices = calculateInputIndices(output_indices);
          ${g.setByOffset("global_idx",y.getByIndices("input_indices"))}
      }`;return{name:"Slice",shaderCache:{hint:`${d.length}_${s.length}_${i.length}`,inputDependencies:["rank"]},getShaderSource:z,getRunData:()=>({outputs:[m],dispatchGroup:{x:Math.ceil(a/64)},programUniforms:I})}},Yh=(e,t)=>{mc(e.inputs,t);let r=hc(e.inputs,t);e.compute(_c(e.inputs,r),{inputs:[0]})},Xh=e=>{let t=e.starts,r=e.ends,a=e.axes;return Le({starts:t,ends:r,axes:a})}}),p1=Z(()=>{"use strict";ge(),ve(),tt(),gr(),be(),yc=e=>{if(!e||e.length!==1)throw new Error("Softmax op requires 1 input.")},wc=(e,t)=>{let r=e.inputs[0],a=r.dims,n=q.size(a),i=a.length,s=q.normalizeAxis(t.axis,i),u=s<a.length-1,d,c=[];u?(c=Array.from({length:i},(N,T)=>T),c[s]=i-1,c[i-1]=s,d=e.compute(bt(r,c),{inputs:[r],outputs:[-1]})[0]):d=r;let m=d.dims,g=m[i-1],y=n/g,b=et(g),v=g/b,I=64;y===1&&(I=256);let z=(N,T)=>T===4?`max(max(${N}.x, ${N}.y), max(${N}.z, ${N}.w))`:T===2?`max(${N}.x, ${N}.y)`:T===3?`max(max(${N}.x, ${N}.y), ${N}.z)`:N,S=G("x",d.dataType,d.dims,b),k=ue("result",d.dataType,d.dims,b),R=S.type.value,C=st(d.dataType)==="f32"?`var threadMax = ${R}(-3.4028234663852886e+38f);`:`var threadMax = ${R}(-65504.0h);`,D=N=>`
      var<workgroup> rowMaxShared : ${R};
      var<workgroup> rowSumShared : ${R};
      var<workgroup> threadShared : array<${R}, ${I}>;

      fn getValue(row: i32, col: i32, row_stride: i32) -> ${R} {
        let index = row * row_stride + col;
        return x[index];
      }

      fn setValue(row: i32, col: i32, row_stride: i32, value: ${R}) {
        let index = row * row_stride + col;
        result[index] = value;
      }
      ${N.registerUniform("packedCols","i32").declareVariables(S,k)}
      ${N.mainStart(I)}
        let gindex = i32(global_idx);
        let lindex = i32(local_idx);
        const wg = ${I};
        let row = gindex / wg;
        let cols = uniforms.packedCols;
        let row_stride : i32 = uniforms.packedCols;

        // find the rows max
        ${C}
        for (var col = lindex; col < cols; col += wg) {
          let value = getValue(row, col, row_stride);
          threadMax = max(threadMax, value);
        }
        if (lindex < cols) {
          threadShared[lindex] = threadMax;
        }
        workgroupBarrier();

        var reduceSize = min(cols, wg);
        for (var currSize = reduceSize >> 1;  currSize > 0; currSize = reduceSize >> 1) {
          reduceSize = currSize + (reduceSize & 1);
          if (lindex < currSize) {
            threadShared[lindex] = max(threadShared[lindex], threadShared[lindex + reduceSize]);
          }
          workgroupBarrier();
        }
        if (lindex == 0) {
          rowMaxShared = ${R}(${z("threadShared[0]",b)});
        }
        workgroupBarrier();

        // find the rows sum
        var threadSum = ${R}(0.0);
        for (var col = lindex; col < cols; col += wg) {
          let subExp = exp(getValue(row, col, row_stride) - rowMaxShared);
          threadSum += subExp;
        }
        threadShared[lindex] = threadSum;
        workgroupBarrier();

        for (var currSize = wg >> 1;  currSize > 0; currSize = currSize >> 1) {
          if (lindex < currSize) {
            threadShared[lindex] = threadShared[lindex] + threadShared[lindex + currSize];
          }
          workgroupBarrier();
        }
        if (lindex == 0) {
          rowSumShared = ${R}(${hr("threadShared[0]",b)});
        }
        workgroupBarrier();

        // calculate final value for each element in the row
        for (var col = lindex; col < cols; col += wg) {
          var value = exp(getValue(row, col, row_stride) - rowMaxShared) / rowSumShared;
          // max operation protects against NaN since all values should be >=0
          value = max(value, ${R}(0.0));
          setValue(row, col, row_stride, value);
        }
      }`,M=e.compute({name:"Softmax",shaderCache:{hint:`${b};${I}`,inputDependencies:["type"]},getRunData:()=>({outputs:[{dims:m,dataType:d.dataType}],dispatchGroup:{x:y},programUniforms:[{type:6,data:v}]}),getShaderSource:D},{inputs:[d],outputs:[u?-1:0]})[0];u&&e.compute(bt(M,c),{inputs:[M]})},Qh=(e,t)=>{yc(e.inputs),wc(e,t)},Jh=e=>Le({axis:e.axis})}),c1=Z(()=>{"use strict";ge(),ve(),be(),ws=e=>Array.from(e.getBigInt64Array(),Number),vc=e=>{if(!e||e.length!==2)throw new Error("Tile requires 2 inputs.");if(e[0].dataType!==1&&e[0].dataType!==10&&e[0].dataType!==6&&e[0].dataType!==12)throw new Error("Tile only support float, float16, int32, and uint32 data types");if(e[1].dataType!==7)throw new Error("Tile `repeats` input should be of int64 data type");if(e[1].dims.length!==1)throw new Error("Tile `repeats` input should be 1-D");if(ws(e[1]).length!==e[0].dims.length)throw new Error("Tile `repeats` input should have same number of elements as rank of input data tensor")},bc=(e,t)=>{let r=[];for(let a=0;a<e.length;++a)r.push(e[a]*t[a]);return r},$c=(e,t)=>{let r=e[0].dims,a=t??ws(e[1]),n=bc(r,a),i=q.size(n),s=e[0].dataType,u=G("input",s,r.length),d=ue("output",s,n.length),c=m=>`
      const inputShape = ${u.indices(...r)};
      ${m.registerUniform("output_size","u32").declareVariables(u,d)}
      ${m.mainStart()}
      ${m.guardAgainstOutOfBoundsWorkgroupSizes("uniforms.output_size")}
      let output_indices = ${d.offsetToIndices("global_idx")};
      var input_indices: ${u.type.indices};
      for (var i = 0; i < ${r.length}; i++) {
        let input_dim_i = ${u.indicesGet("uniforms.input_shape","i")};
        let input_dim_value = ${d.indicesGet("output_indices","i")}  % input_dim_i;

        ${u.indicesSet("input_indices","i","input_dim_value")}
      }
      ${d.setByOffset("global_idx",u.getByIndices("input_indices"))}
    }`;return{name:"Tile",shaderCache:{hint:`${a}`,inputDependencies:["rank"]},getRunData:()=>({outputs:[{dims:n,dataType:e[0].dataType}],dispatchGroup:{x:Math.ceil(i/64)},programUniforms:[{type:12,data:i},...ce(e[0].dims,n)]}),getShaderSource:c}},eg=e=>{vc(e.inputs),e.compute($c(e.inputs),{inputs:[0]})}}),f1=Z(()=>{"use strict";ge(),ve(),be(),xc=(e,t,r,a,n)=>{let i=ue("output_data",n,r.length,4),s=G("a_data",t[1].dataType,t[1].dims.length,4),u=G("b_data",t[2].dataType,t[2].dims.length,4),d=G("c_data",t[0].dataType,t[0].dims.length,4),c,m=(g,y,b)=>`select(${y}, ${g}, ${b})`;if(!a)c=i.setByOffset("global_idx",m(s.getByOffset("global_idx"),u.getByOffset("global_idx"),d.getByOffset("global_idx")));else{let g=(y,b,v="")=>{let I=`a_data[index_a${b}][component_a${b}]`,z=`b_data[index_b${b}][component_b${b}]`,S=`bool(c_data[index_c${b}] & (0xffu << (component_c${b} * 8)))`;return`
            let output_indices${b} = ${i.offsetToIndices(`global_idx * 4u + ${b}u`)};
            let offset_a${b} = ${s.broadcastedIndicesToOffset(`output_indices${b}`,i)};
            let offset_b${b} = ${u.broadcastedIndicesToOffset(`output_indices${b}`,i)};
            let offset_c${b} = ${d.broadcastedIndicesToOffset(`output_indices${b}`,i)};
            let index_a${b} = offset_a${b} / 4u;
            let index_b${b} = offset_b${b} / 4u;
            let index_c${b} = offset_c${b} / 4u;
            let component_a${b} = offset_a${b} % 4u;
            let component_b${b} = offset_b${b} % 4u;
            let component_c${b} = offset_c${b} % 4u;
            ${y}[${b}] = ${v}(${m(I,z,S)});
          `};n===9?c=`
            var data = vec4<u32>(0);
            ${g("data",0,"u32")}
            ${g("data",1,"u32")}
            ${g("data",2,"u32")}
            ${g("data",3,"u32")}
            output_data[global_idx] = dot(vec4<u32>(0x1, 0x100, 0x10000, 0x1000000), vec4<u32>(data));`:c=`
            ${g("output_data[global_idx]",0)}
            ${g("output_data[global_idx]",1)}
            ${g("output_data[global_idx]",2)}
            ${g("output_data[global_idx]",3)}
          `}return`
        ${e.registerUniform("vec_size","u32").declareVariables(d,s,u,i)}
        ${e.mainStart()}
        ${e.guardAgainstOutOfBoundsWorkgroupSizes("uniforms.vec_size")}
        ${c}
      }`},kc=e=>{let t=e[1].dims,r=e[2].dims,a=e[0].dims,n=e[1].dataType,i=!(q.areEqual(t,r)&&q.areEqual(r,a)),s=t,u=q.size(t);if(i){let c=ea.calcShape(ea.calcShape(t,r,!1),a,!1);if(!c)throw new Error("Can't perform where op on the given tensors");s=c,u=q.size(s)}let d=Math.ceil(u/4);return{name:"Where",shaderCache:{inputDependencies:["rank","rank","rank"]},getShaderSource:c=>xc(c,e,s,i,n),getRunData:()=>({outputs:[{dims:s,dataType:n}],dispatchGroup:{x:Math.ceil(u/64/4)},programUniforms:[{type:12,data:d},...ce(a,t,r,s)]})}},tg=e=>{e.compute(kc(e.inputs))}}),m1=Z(()=>{"use strict";T_(),no(),I_(),z_(),C_(),A_(),R_(),N_(),U_(),L_(),F_(),q_(),W_(),G_(),V_(),H_(),j_(),K_(),Z_(),Y_(),X_(),Q_(),J_(),e1(),t1(),r1(),bh(),a1(),n1(),i1(),s1(),o1(),ao(),u1(),Eh(),l1(),d1(),p1(),kh(),c1(),gr(),io(),f1(),rg=new Map([["Abs",[Hf]],["Acos",[jf]],["Acosh",[Kf]],["Add",[zm]],["ArgMax",[qf,zs]],["ArgMin",[Ff,zs]],["Asin",[Zf]],["Asinh",[Yf]],["Atan",[Xf]],["Atanh",[Qf]],["Attention",[Wf]],["AveragePool",[Bh,Dh]],["BatchNormalization",[Gf]],["BiasAdd",[Vf]],["BiasSplitGelu",[Im]],["Cast",[em,Jf]],["Ceil",[rm]],["Clip",[tm]],["Concat",[Um,Lm]],["Conv",[Bs,Ds]],["ConvTranspose",[Ym,Zm]],["Cos",[am]],["Cosh",[nm]],["CumSum",[Xm,Qm]],["DepthToSpace",[Jm,eh]],["DequantizeLinear",[qh,Wh]],["DFT",[th,rh]],["Div",[Cm]],["Einsum",[ah,nh]],["Elu",[im,Da]],["Equal",[Am]],["Erf",[sm]],["Exp",[om]],["Expand",[ih]],["FastGelu",[sh]],["Floor",[um]],["FusedConv",[Bs,Ds]],["Gather",[uh,oh]],["GatherElements",[mh,fh]],["GatherBlockQuantized",[ph,ch]],["GatherND",[lh,dh]],["Gelu",[lm]],["Gemm",[gh,hh]],["GlobalAveragePool",[Nh,Mh]],["GlobalMaxPool",[Fh,Lh]],["Greater",[Bm]],["GreaterOrEqual",[Nm]],["GridSample",[_h,yh]],["GroupQueryAttention",[Th]],["HardSigmoid",[_m,gm]],["HardSwish",[ym]],["InstanceNormalization",[Ih]],["LayerNormalization",[zh]],["LeakyRelu",[dm,Da]],["Less",[Mm]],["LessOrEqual",[Pm]],["Log",[Em]],["MatMul",[Ch]],["MatMulNBits",[Ah,Rh]],["MaxPool",[Ph,Uh]],["Mul",[Rm]],["MultiHeadAttention",[vh,wh]],["Neg",[cm]],["Not",[pm]],["Pad",[Oh]],["Pow",[Om]],["QuickGelu",[Tm,Da]],["Range",[Gh]],["Reciprocal",[fm]],["ReduceMin",[Mf]],["ReduceMean",[Af]],["ReduceMax",[Bf]],["ReduceSum",[Pf]],["ReduceProd",[Nf]],["ReduceL1",[Rf]],["ReduceL2",[Of]],["ReduceLogSum",[Lf]],["ReduceLogSumExp",[Df]],["ReduceSumSquare",[Uf]],["Relu",[mm]],["Resize",[jh,Kh]],["RotaryEmbedding",[Sh]],["ScatterND",[Hh,Vh]],["Sigmoid",[hm]],["Sin",[wm]],["Sinh",[vm]],["Slice",[Yh,Xh]],["SkipLayerNormalization",[Zh]],["Split",[$h,xh]],["Sqrt",[bm]],["Softmax",[Qh,Jh]],["Sub",[Dm]],["Tan",[$m]],["Tanh",[xm]],["ThresholdedRelu",[Sm,Da]],["Tile",[eg]],["Transpose",[wf,vf]],["Where",[tg]]])}),h1=Z(()=>{"use strict";xt(),rr(),be(),ag=class{constructor(e){this.backend=e,this.repo=new Map,this.attributesBound=!1}getArtifact(e){return this.repo.get(e)}setArtifact(e,t){this.repo.set(e,t)}run(e,t,r,a,n){$t(e.programInfo.name);let i=this.backend.device,s=this.backend.getComputePassEncoder();this.backend.writeTimestamp(this.backend.pendingDispatchNumber*2);let u=[];for(let c of t)u.push({binding:u.length,resource:{buffer:c.buffer}});for(let c of r)u.push({binding:u.length,resource:{buffer:c.buffer}});n&&u.push({binding:u.length,resource:n});let d=i.createBindGroup({layout:e.computePipeline.getBindGroupLayout(0),entries:u,label:e.programInfo.name});if(this.backend.sessionStatus==="capturing"){let c={kernelId:this.backend.currentKernelId,computePipeline:e.computePipeline,bindGroup:d,dispatchGroup:a};this.backend.capturedCommandList.get(this.backend.currentSessionId).push(c)}s.setPipeline(e.computePipeline),s.setBindGroup(0,d),s.dispatchWorkgroups(...a),this.backend.writeTimestamp(this.backend.pendingDispatchNumber*2+1),this.backend.pendingDispatchNumber++,(this.backend.pendingDispatchNumber>=this.backend.maxDispatchNumber||this.backend.queryType==="at-passes")&&this.backend.endComputePass(),this.backend.pendingDispatchNumber>=this.backend.maxDispatchNumber&&this.backend.flush(),mt(e.programInfo.name)}dispose(){}build(e,t){$t(e.name);let r=this.backend.device,a=[];[{feature:"shader-f16",extension:"f16"},{feature:"subgroups",extension:"subgroups"}].forEach(c=>{r.features.has(c.feature)&&a.push(`enable ${c.extension};`)});let n=yf(t,this.backend.device.limits),i=e.getShaderSource(n),s=`${a.join(`
`)}
${n.additionalImplementations}
${i}`,u=r.createShaderModule({code:s,label:e.name});De("verbose",()=>`[WebGPU] ${e.name} shader code: ${s}`);let d=r.createComputePipeline({compute:{module:u,entryPoint:"main"},layout:"auto",label:e.name});return mt(e.name),{programInfo:e,computePipeline:d,uniformVariablesInfo:n.variablesInfo}}normalizeDispatchGroupSize(e){let t=typeof e=="number"?e:e.x,r=typeof e=="number"?1:e.y||1,a=typeof e=="number"?1:e.z||1,n=this.backend.device.limits.maxComputeWorkgroupsPerDimension;if(t<=n&&r<=n&&a<=n)return[t,r,a];let i=t*r*a,s=Math.ceil(Math.sqrt(i));if(s>n){if(s=Math.ceil(Math.cbrt(i)),s>n)throw new Error("Total dispatch size exceeds WebGPU maximum.");return[s,s,s]}else return[s,s,1]}}}),ng={};ra(ng,{WebGpuBackend:()=>ig});g1=Z(()=>{"use strict";xt(),ge(),rr(),ff(),S_(),m1(),h1(),Sc=(e,t)=>{if(t.length!==e.length)throw new Error(`inputDependencies length ${t.length} is not equal to inputTensors length ${e.length}.`);let r=[];for(let a=0;a<e.length;++a){let n=e[a].dataType;switch(t[a]){case"none":{r.push("");break}case"type":{r.push(`${n}`);break}case"rank":{let i=e[a].dims.length;r.push(`${n};${i}`);break}case"dims":{let i=e[a].dims.join(",");r.push(`${n};${i}`);break}default:throw new Error(`unsupported input dependency: ${t[a]}`)}}return r.join("|")},Ec=(e,t,r)=>{let a=e.name;return e.shaderCache?.hint&&(a+="["+e.shaderCache.hint+"]"),a+=":"+r+`:${Sc(t,e.shaderCache?.inputDependencies??new Array(t.length).fill("dims"))}`,a},Tc=class{constructor(e){e&&(this.architecture=e.architecture,this.vendor=e.vendor)}isArchitecture(e){return this.architecture===e}isVendor(e){return this.vendor===e}},ig=class{constructor(){this.currentSessionId=null,this.currentKernelId=null,this.commandEncoder=null,this.computePassEncoder=null,this.maxDispatchNumber=16,this.pendingDispatchNumber=0,this.pendingKernels=[],this.pendingQueries=new Map,this.sessionStatus="default",this.capturedCommandList=new Map,this.capturedPendingKernels=new Map,this.sessionExternalDataMapping=new Map}get currentKernelCustomData(){if(this.currentKernelId===null)throw new Error("currentKernelCustomData(): currentKernelId is null. (should not happen)");let e=this.kernelCustomData.get(this.currentKernelId);return e||(e={},this.kernelCustomData.set(this.currentKernelId,e)),e}async initialize(e,t){this.env=e;let r=[],a={requiredLimits:{maxComputeWorkgroupStorageSize:t.limits.maxComputeWorkgroupStorageSize,maxComputeWorkgroupsPerDimension:t.limits.maxComputeWorkgroupsPerDimension,maxStorageBufferBindingSize:t.limits.maxStorageBufferBindingSize,maxBufferSize:t.limits.maxBufferSize,maxComputeInvocationsPerWorkgroup:t.limits.maxComputeInvocationsPerWorkgroup,maxComputeWorkgroupSizeX:t.limits.maxComputeWorkgroupSizeX,maxComputeWorkgroupSizeY:t.limits.maxComputeWorkgroupSizeY,maxComputeWorkgroupSizeZ:t.limits.maxComputeWorkgroupSizeZ},requiredFeatures:r},n=u=>t.features.has(u)&&r.push(u)&&!0;n("chromium-experimental-timestamp-query-inside-passes")||n("timestamp-query"),n("shader-f16"),n("subgroups"),this.device=await t.requestDevice(a);let i=t,s=t.info??(typeof i.requestAdapterInfo=="function"?await i.requestAdapterInfo():void 0);this.adapterInfo=new Tc(s),this.gpuDataManager=gf(this),this.programManager=new ag(this),this.kernels=new Map,this.kernelPersistentData=new Map,this.kernelCustomData=new Map,Js(e.logLevel,!!e.debug),this.device.onuncapturederror=u=>{u.error instanceof GPUValidationError&&console.error(`An uncaught WebGPU validation error was raised: ${u.error.message}`)},Object.defineProperty(this.env.webgpu,"device",{value:this.device,writable:!1,enumerable:!0,configurable:!0}),Object.defineProperty(this.env.webgpu,"adapter",{value:t,writable:!1,enumerable:!0,configurable:!1}),this.setQueryType()}dispose(){typeof this.querySet<"u"&&this.querySet.destroy(),this.gpuDataManager.dispose(),this.device&&this.env?.webgpu&&this.device.lost.then(()=>{delete this.env.webgpu.device})}getCommandEncoder(){return this.commandEncoder||(this.commandEncoder=this.device.createCommandEncoder()),this.commandEncoder}getComputePassEncoder(){if(!this.computePassEncoder){let e=this.getCommandEncoder(),t={};this.queryType==="at-passes"&&(t.timestampWrites={querySet:this.querySet,beginningOfPassWriteIndex:this.pendingDispatchNumber*2,endOfPassWriteIndex:this.pendingDispatchNumber*2+1}),this.computePassEncoder=e.beginComputePass(t)}return this.computePassEncoder}endComputePass(){this.computePassEncoder&&(this.computePassEncoder.end(),this.computePassEncoder=null)}flush(){if(!this.commandEncoder)return;$t(),this.endComputePass();let e;this.queryType!=="none"&&(this.commandEncoder.resolveQuerySet(this.querySet,0,this.pendingDispatchNumber*2,this.queryResolveBuffer,0),e=this.device.createBuffer({size:this.pendingDispatchNumber*2*8,usage:GPUBufferUsage.MAP_READ|GPUBufferUsage.COPY_DST}),this.pendingQueries.set(e,this.pendingKernels),this.pendingKernels=[],this.commandEncoder.copyBufferToBuffer(this.queryResolveBuffer,0,e,0,this.pendingDispatchNumber*2*8)),this.device.queue.submit([this.commandEncoder.finish()]),this.gpuDataManager.refreshPendingBuffers(),this.commandEncoder=null,this.pendingDispatchNumber=0,this.queryType!=="none"&&e.mapAsync(GPUMapMode.READ).then(()=>{let t=new BigUint64Array(e.getMappedRange()),r=this.pendingQueries.get(e);for(let a=0;a<t.length/2;a++){let n=r[a],i=n.kernelId,s=this.kernels.get(i),u=s.kernelType,d=s.kernelName,c=n.programName,m=n.inputTensorViews,g=n.outputTensorViews,y=t[a*2],b=t[a*2+1];typeof this.queryTimeBase>"u"&&(this.queryTimeBase=y);let v=Number(y-this.queryTimeBase),I=Number(b-this.queryTimeBase);if(!Number.isSafeInteger(v)||!Number.isSafeInteger(I))throw new RangeError("incorrect timestamp range");if(this.env.webgpu.profiling?.ondata)this.env.webgpu.profiling.ondata({version:1,inputsMetadata:m.map(z=>({dims:z.dims,dataType:tr(z.dataType)})),outputsMetadata:g.map(z=>({dims:z.dims,dataType:tr(z.dataType)})),kernelId:i,kernelType:u,kernelName:d,programName:c,startTime:v,endTime:I});else{let z="";m.forEach((k,R)=>{z+=`input[${R}]: [${k.dims}] | ${tr(k.dataType)}, `});let S="";g.forEach((k,R)=>{S+=`output[${R}]: [${k.dims}] | ${tr(k.dataType)}, `}),console.log(`[profiling] kernel "${i}|${u}|${d}|${c}" ${z}${S}start time: ${v} ns, execution time: ${I-v} ns`)}Pa("GPU",`${c}::${y}::${b}`)}e.unmap(),this.pendingQueries.delete(e)}),mt()}run(e,t,r,a,n,i){$t(e.name);let s=[];for(let k=0;k<t.length;++k){let R=t[k].data;if(R===0)continue;let C=this.gpuDataManager.get(R);if(!C)throw new Error(`no GPU data for input: ${R}`);s.push(C)}let{outputs:u,dispatchGroup:d,programUniforms:c}=e.getRunData(t),m=r.length===0?u.map((k,R)=>R):r;if(m.length!==u.length)throw new Error(`Output size ${m.length} must be equal to ${u.length}.`);let g=[],y=[];for(let k=0;k<u.length;++k){if(!Number.isInteger(m[k])||m[k]<-3||m[k]>=i)throw new Error(`Invalid output index: ${m[k]}`);if(m[k]===-3)continue;let R=m[k]===-1,C=m[k]===-2,D=R||C?n(u[k].dataType,u[k].dims):a(m[k],u[k].dataType,u[k].dims);if(g.push(D),D.data===0)continue;let M=this.gpuDataManager.get(D.data);if(!M)throw new Error(`no GPU data for output: ${D.data}`);if(R&&this.temporaryData.push(M),C){let N=this.kernelPersistentData.get(this.currentKernelId);N||(N=[],this.kernelPersistentData.set(this.currentKernelId,N)),N.push(M)}y.push(M)}if(s.length!==t.length||y.length!==g.length){if(y.length===0)return mt(e.name),g;throw new Error(`Program ${e.name} has zero-sized tensor(s) in inputs or outputs. This is not supported now.`)}let b;if(c){let k=0,R=[];c.forEach(N=>{let T=typeof N.data=="number"?[N.data]:N.data;if(T.length===0)return;let K=N.type===10?2:4,X,oe;N.type===10?(oe=T.length>4?16:T.length>2?8:T.length*K,X=T.length>4?16:K*T.length):(oe=T.length<=2?T.length*K:16,X=16),k=Math.ceil(k/oe)*oe,R.push(k);let ne=N.type===10?8:4;k+=T.length>4?Math.ceil(T.length/ne)*X:T.length*K});let C=16;k=Math.ceil(k/C)*C;let D=new ArrayBuffer(k);c.forEach((N,T)=>{let K=R[T],X=typeof N.data=="number"?[N.data]:N.data;if(N.type===6)new Int32Array(D,K,X.length).set(X);else if(N.type===12)new Uint32Array(D,K,X.length).set(X);else if(N.type===10)new Uint16Array(D,K,X.length).set(X);else if(N.type===1)new Float32Array(D,K,X.length).set(X);else throw new Error(`Unsupported uniform type: ${tr(N.type)}`)});let M=this.gpuDataManager.create(k,GPUBufferUsage.COPY_DST|GPUBufferUsage.UNIFORM);this.device.queue.writeBuffer(M.buffer,0,D,0,k),this.gpuDataManager.release(M.id),b={offset:0,size:k,buffer:M.buffer}}let v=this.programManager.normalizeDispatchGroupSize(d),I=v[1]===1&&v[2]===1,z=Ec(e,t,I),S=this.programManager.getArtifact(z);if(S||(S=this.programManager.build(e,v),this.programManager.setArtifact(z,S),De("info",()=>`[artifact] key: ${z}, programName: ${e.name}`)),c&&S.uniformVariablesInfo){if(c.length!==S.uniformVariablesInfo.length)throw new Error(`Uniform variables count mismatch: expect ${S.uniformVariablesInfo.length}, got ${c.length} in program "${S.programInfo.name}".`);for(let k=0;k<c.length;k++){let R=c[k],C=R.type,D=typeof R.data=="number"?1:R.data.length,[M,N]=S.uniformVariablesInfo[k];if(C!==M||D!==N)throw new Error(`Uniform variable ${k} mismatch: expect type ${M} with size ${N}, got type ${C} with size ${D} in program "${S.programInfo.name}".`)}}if(De("info",()=>`[ProgramManager] run "${e.name}" (key=${z}) with ${v[0]}x${v[1]}x${v[2]}`),this.queryType!=="none"||this.sessionStatus==="capturing"){let k={kernelId:this.currentKernelId,programName:S.programInfo.name,inputTensorViews:t,outputTensorViews:g};this.pendingKernels.push(k),this.sessionStatus==="capturing"&&this.capturedPendingKernels.get(this.currentSessionId).push(k)}return this.programManager.run(S,s,y,v,b),mt(e.name),g}upload(e,t){this.gpuDataManager.upload(e,t)}memcpy(e,t){this.gpuDataManager.memcpy(e,t)}async download(e,t){await this.gpuDataManager.download(e,t)}alloc(e){return this.gpuDataManager.create(e).id}free(e){return this.gpuDataManager.release(e)}createKernel(e,t,r,a){let n=rg.get(e);if(!n)throw new Error(`kernel not implemented: ${e}`);let i={kernelType:e,kernelName:a,kernelEntry:n[0],attributes:[n[1],r]};this.kernels.set(t,i)}releaseKernel(e){let t=this.kernelPersistentData.get(e);if(t){for(let r of t)this.gpuDataManager.release(r.id);this.kernelPersistentData.delete(e)}this.kernelCustomData.delete(e),this.kernels.delete(e)}computeKernel(e,t,r){let a=this.kernels.get(e);if(!a)throw new Error(`kernel not created: ${e}`);let n=a.kernelType,i=a.kernelName,s=a.kernelEntry,u=a.attributes;if(this.currentKernelId!==null)throw new Error(`kernel "[${n}] ${i}" is not allowed to be called recursively`);this.currentKernelId=e,u[0]&&(u[1]=u[0](u[1]),u[0]=void 0),De("info",()=>`[WebGPU] Start to run kernel "[${n}] ${i}"...`);let d=this.env.debug;this.temporaryData=[];try{return d&&this.device.pushErrorScope("validation"),s(t,u[1]),0}catch(c){return r.push(Promise.resolve(`[WebGPU] Kernel "[${n}] ${i}" failed. ${c}`)),1}finally{d&&r.push(this.device.popErrorScope().then(c=>c?`GPU validation error for kernel "[${n}] ${i}": ${c.message}`:null));for(let c of this.temporaryData)this.gpuDataManager.release(c.id);this.temporaryData=[],this.currentKernelId=null}}registerBuffer(e,t,r,a){let n=this.sessionExternalDataMapping.get(e);n||(n=new Map,this.sessionExternalDataMapping.set(e,n));let i=n.get(t),s=this.gpuDataManager.registerExternalBuffer(r,a,i);return n.set(t,[s,r]),s}unregisterBuffers(e){let t=this.sessionExternalDataMapping.get(e);t&&(t.forEach(r=>this.gpuDataManager.unregisterExternalBuffer(r[0])),this.sessionExternalDataMapping.delete(e))}getBuffer(e){let t=this.gpuDataManager.get(e);if(!t)throw new Error(`no GPU data for buffer: ${e}`);return t.buffer}createDownloader(e,t,r){return async()=>{let a=await Es(this,e,t);return eo(a.buffer,r)}}writeTimestamp(e){this.queryType==="inside-passes"&&this.computePassEncoder.writeTimestamp(this.querySet,e)}setQueryType(){this.queryType="none",(this.env.webgpu.profiling?.mode==="default"||(typeof this.env.trace>"u"?this.env.wasm.trace:this.env.trace))&&(this.device.features.has("chromium-experimental-timestamp-query-inside-passes")?this.queryType="inside-passes":this.device.features.has("timestamp-query")&&(this.queryType="at-passes"),this.queryType!=="none"&&typeof this.querySet>"u"&&(this.querySet=this.device.createQuerySet({type:"timestamp",count:this.maxDispatchNumber*2}),this.queryResolveBuffer=this.device.createBuffer({size:this.maxDispatchNumber*2*8,usage:GPUBufferUsage.COPY_SRC|GPUBufferUsage.QUERY_RESOLVE})))}captureBegin(){De("info","captureBegin"),this.capturedCommandList.get(this.currentSessionId)||this.capturedCommandList.set(this.currentSessionId,[]),this.capturedPendingKernels.get(this.currentSessionId)||this.capturedPendingKernels.set(this.currentSessionId,[]),this.flush(),this.sessionStatus="capturing"}captureEnd(){De("info","captureEnd"),this.flush(),this.sessionStatus="default"}replay(){De("info","replay"),this.sessionStatus="replaying";let e=this.capturedCommandList.get(this.currentSessionId),t=this.capturedPendingKernels.get(this.currentSessionId),r=e.length;this.pendingKernels=[];for(let a=0;a<r;a++){let n=this.getComputePassEncoder(),i=e[a];this.writeTimestamp(this.pendingDispatchNumber*2),n.setPipeline(i.computePipeline),n.setBindGroup(0,i.bindGroup),n.dispatchWorkgroups(...i.dispatchGroup),this.writeTimestamp(this.pendingDispatchNumber*2+1),this.pendingDispatchNumber++,this.queryType!=="none"&&this.pendingKernels.push(t[a]),(this.pendingDispatchNumber>=this.maxDispatchNumber||this.queryType==="at-passes")&&this.endComputePass(),this.pendingDispatchNumber>=this.maxDispatchNumber&&this.flush()}this.flush(),this.sessionStatus="default"}onCreateSession(){this.gpuDataManager.onCreateSession()}onReleaseSession(e){this.unregisterBuffers(e),this.capturedCommandList.has(e)&&this.capturedCommandList.delete(e),this.capturedPendingKernels.has(e)&&this.capturedPendingKernels.delete(e),this.gpuDataManager.onReleaseSession(e)}onRunStart(e){this.currentSessionId=e,this.setQueryType()}}}),sg={};ra(sg,{init:()=>og});_1=Z(()=>{"use strict";ge(),rr(),ve(),k_(),Tn=class ug{constructor(t,r,a,n){this.module=t,this.dataType=r,this.data=a,this.dims=n}getFloat32Array(){if(this.dataType!==1)throw new Error("Invalid data type");let t=q.size(this.dims);return t===0?new Float32Array:new Float32Array(this.module.HEAP8.buffer,this.data,t)}getBigInt64Array(){if(this.dataType!==7)throw new Error("Invalid data type");let t=q.size(this.dims);return t===0?new BigInt64Array:new BigInt64Array(this.module.HEAP8.buffer,this.data,t)}getInt32Array(){if(this.dataType!==6)throw new Error("Invalid data type");let t=q.size(this.dims);return t===0?new Int32Array:new Int32Array(this.module.HEAP8.buffer,this.data,t)}getUint16Array(){if(this.dataType!==10&&this.dataType!==4)throw new Error("Invalid data type");let t=q.size(this.dims);return t===0?new Uint16Array:new Uint16Array(this.module.HEAP8.buffer,this.data,t)}reshape(t){if(q.size(t)!==q.size(this.dims))throw new Error("Invalid new shape");return new ug(this.module,this.dataType,this.data,t)}},Ic=class{constructor(e,t,r){this.module=e,this.backend=t,this.customDataOffset=0,this.customDataSize=0,this.adapterInfo=t.adapterInfo,this.deviceLimits=t.device.limits;let a=e.PTR_SIZE,n=r/e.PTR_SIZE,i=a===4?"i32":"i64";this.opKernelContext=Number(e.getValue(a*n++,i));let s=Number(e.getValue(a*n++,i));this.outputCount=Number(e.getValue(a*n++,i)),this.customDataOffset=Number(e.getValue(a*n++,"*")),this.customDataSize=Number(e.getValue(a*n++,i));let u=[];for(let d=0;d<s;d++){let c=Number(e.getValue(a*n++,i)),m=Number(e.getValue(a*n++,"*")),g=Number(e.getValue(a*n++,i)),y=[];for(let b=0;b<g;b++)y.push(Number(e.getValue(a*n++,i)));u.push(new Tn(e,c,m,y))}this.inputs=u}get kernelCustomData(){return this.backend.currentKernelCustomData}get customDataBuffer(){return this.module.HEAPU8.subarray(this.customDataOffset,this.customDataOffset+this.customDataSize)}compute(e,t){let r=t?.inputs?.map(s=>typeof s=="number"?this.inputs[s]:s)??this.inputs,a=t?.outputs??[],n=(s,u,d)=>new Tn(this.module,u,this.output(s,d),d),i=(s,u)=>{let d=Dr(s,u);if(!d)throw new Error(`Unsupported data type: ${s}`);let c=d>0?this.backend.gpuDataManager.create(d).id:0;return new Tn(this.module,s,c,u)};return this.backend.run(e,r,a,n,i,this.outputCount)}output(e,t){let r=this.module.stackSave();try{let a=this.module.PTR_SIZE,n=a===4?"i32":"i64",i=this.module.stackAlloc((1+t.length)*a);this.module.setValue(i,t.length,n);for(let s=0;s<t.length;s++)this.module.setValue(i+a*(s+1),t[s],n);return this.module._JsepOutput(this.opKernelContext,e,i)}catch(a){throw new Error(`Failed to generate kernel's output[${e}] with dims [${t}]. If you are running with pre-allocated output, please make sure the output type/dims are correct. Error: ${a}`)}finally{this.module.stackRestore(r)}}},og=async(e,t,r,a)=>{let n=t.jsepInit;if(!n)throw new Error("Failed to initialize JSEP. The WebAssembly module is not built with JSEP support.");if(e==="webgpu"){let i=(g1(),Na(ng)).WebGpuBackend,s=new i;await s.initialize(r,a),n("webgpu",[s,u=>s.alloc(Number(u)),u=>s.free(u),(u,d,c,m=!1)=>{if(m)De("verbose",()=>`[WebGPU] jsepCopyGpuToGpu: src=${Number(u)}, dst=${Number(d)}, size=${Number(c)}`),s.memcpy(Number(u),Number(d));else{De("verbose",()=>`[WebGPU] jsepCopyCpuToGpu: dataOffset=${Number(u)}, gpuDataId=${Number(d)}, size=${Number(c)}`);let g=t.HEAPU8.subarray(Number(u>>>0),Number(u>>>0)+Number(c));s.upload(Number(d),g)}},async(u,d,c)=>{De("verbose",()=>`[WebGPU] jsepCopyGpuToCpu: gpuDataId=${u}, dataOffset=${d}, size=${c}`),await s.download(Number(u),()=>t.HEAPU8.subarray(Number(d)>>>0,Number(d+c)>>>0))},(u,d,c)=>s.createKernel(u,Number(d),c,t.UTF8ToString(t._JsepGetNodeName(Number(d)))),u=>s.releaseKernel(u),(u,d,c,m)=>{De("verbose",()=>`[WebGPU] jsepRun: sessionHandle=${c}, kernel=${u}, contextDataOffset=${d}`);let g=new Ic(t,s,Number(d));return s.computeKernel(Number(u),g,m)},()=>s.captureBegin(),()=>s.captureEnd(),()=>s.replay()])}else{let i=new hf(r);n("webnn",[i,()=>i.reserveTensorId(),s=>i.releaseTensorId(s),async(s,u,d,c,m)=>i.ensureTensor(s,u,d,c,m),(s,u)=>{i.uploadTensor(s,u)},async(s,u)=>i.downloadTensor(s,u),(s,u)=>i.registerMLContext(s,u),!!r.trace])}}}),pg=Z(()=>{"use strict";xt(),b_(),$_(),ge(),Ur(),Zs(),Qs(),zc=(e,t)=>{Ue()._OrtInit(e,t)!==0&&Pe("Can't initialize onnxruntime.")},co=async e=>{zc(e.wasm.numThreads,On(e.logLevel))},fo=async(e,t)=>{Ue().asyncInit?.();let r=e.webgpu.adapter;if(t==="webgpu"){if(typeof navigator>"u"||!navigator.gpu)throw new Error("WebGPU is not supported in current environment");if(r){if(typeof r.limits!="object"||typeof r.features!="object"||typeof r.requestDevice!="function")throw new Error("Invalid GPU adapter set in `env.webgpu.adapter`. It must be a GPUAdapter object.")}else{let a=e.webgpu.powerPreference;if(a!==void 0&&a!=="low-power"&&a!=="high-performance")throw new Error(`Invalid powerPreference setting: "${a}"`);let n=e.webgpu.forceFallbackAdapter;if(n!==void 0&&typeof n!="boolean")throw new Error(`Invalid forceFallbackAdapter setting: "${n}"`);if(r=await navigator.gpu.requestAdapter({powerPreference:a,forceFallbackAdapter:n}),!r)throw new Error('Failed to get GPU adapter. You may need to enable flag "--enable-unsafe-webgpu" if you are using Chrome.')}}if(t==="webnn"&&(typeof navigator>"u"||!navigator.ml))throw new Error("WebNN is not supported in current environment");{let a=(_1(),Na(sg)).init;t==="webgpu"&&await a("webgpu",Ue(),e,r),t==="webnn"&&await a("webnn",Ue(),e)}},pr=new Map,Cc=e=>{let t=Ue(),r=t.stackSave();try{let a=t.PTR_SIZE,n=t.stackAlloc(2*a);t._OrtGetInputOutputCount(e,n,n+a)!==0&&Pe("Can't get session input/output count.");let i=a===4?"i32":"i64";return[Number(t.getValue(n,i)),Number(t.getValue(n+a,i))]}finally{t.stackRestore(r)}},vs=(e,t)=>{let r=Ue(),a=r.stackSave(),n=0;try{let i=r.PTR_SIZE,s=r.stackAlloc(2*i);r._OrtGetInputOutputMetadata(e,t,s,s+i)!==0&&Pe("Can't get session input/output metadata.");let u=Number(r.getValue(s,"*"));n=Number(r.getValue(s+i,"*"));let d=r.HEAP32[n/4];if(d===0)return[u,0];let c=r.HEAPU32[n/4+1],m=[];for(let g=0;g<c;g++){let y=Number(r.getValue(n+8+g*i,"*"));m.push(y!==0?r.UTF8ToString(y):Number(r.getValue(n+8+(g+c)*i,"*")))}return[u,d,m]}finally{r.stackRestore(a),n!==0&&r._OrtFree(n)}},Pn=e=>{let t=Ue(),r=t._malloc(e.byteLength);if(r===0)throw new Error(`Can't create a session. failed to allocate a buffer of size ${e.byteLength}.`);return t.HEAPU8.set(e,r),[r,e.byteLength]},mo=async(e,t)=>{let r,a,n=Ue();Array.isArray(e)?[r,a]=e:e.buffer===n.HEAPU8.buffer?[r,a]=[e.byteOffset,e.byteLength]:[r,a]=Pn(e);let i=0,s=0,u=0,d=[],c=[],m=[];try{if([s,d]=await lf(t),t?.externalData&&n.mountExternalData){let C=[];for(let D of t.externalData){let M=typeof D=="string"?D:D.path,N=typeof D=="string"?D:D.data;C.push(Ln(N).then(T=>{n.mountExternalData(M,T)}))}await Promise.all(C)}for(let C of t?.executionProviders??[])if((typeof C=="string"?C:C.name)==="webnn"){if(n.shouldTransferToMLTensor=!1,typeof C!="string"){let D=C,M=D?.context,N=D?.gpuDevice,T=D?.deviceType,K=D?.powerPreference;M?n.currentContext=M:N?n.currentContext=await n.webnnCreateMLContext(N):n.currentContext=await n.webnnCreateMLContext({deviceType:T,powerPreference:K})}else n.currentContext=await n.webnnCreateMLContext();break}i=await n._OrtCreateSession(r,a,s),n.webgpuOnCreateSession?.(i),i===0&&Pe("Can't create a session."),n.jsepOnCreateSession?.(),n.currentContext&&(n.webnnRegisterMLContext(i,n.currentContext),n.currentContext=void 0,n.shouldTransferToMLTensor=!0);let[g,y]=Cc(i),b=!!t?.enableGraphCapture,v=[],I=[],z=[],S=[],k=[];for(let C=0;C<g;C++){let[D,M,N]=vs(i,C);D===0&&Pe("Can't get an input name."),c.push(D);let T=n.UTF8ToString(D);v.push(T),z.push(M===0?{name:T,isTensor:!1}:{name:T,isTensor:!0,type:tr(M),shape:N})}for(let C=0;C<y;C++){let[D,M,N]=vs(i,C+g);D===0&&Pe("Can't get an output name."),m.push(D);let T=n.UTF8ToString(D);I.push(T),S.push(M===0?{name:T,isTensor:!1}:{name:T,isTensor:!0,type:tr(M),shape:N});{if(b&&t?.preferredOutputLocation===void 0){k.push("gpu-buffer");continue}let K=typeof t?.preferredOutputLocation=="string"?t.preferredOutputLocation:t?.preferredOutputLocation?.[T]??"cpu",X=n.webnnIsGraphOutput;if(K==="cpu"&&X&&X(i,T)){k.push("ml-tensor-cpu-output");continue}if(K!=="cpu"&&K!=="cpu-pinned"&&K!=="gpu-buffer"&&K!=="ml-tensor")throw new Error(`Not supported preferred output location: ${K}.`);if(b&&K!=="gpu-buffer")throw new Error(`Not supported preferred output location: ${K}. Only 'gpu-buffer' location is supported when enableGraphCapture is true.`);k.push(K)}}let R=null;return k.some(C=>C==="gpu-buffer"||C==="ml-tensor"||C==="ml-tensor-cpu-output")&&(u=n._OrtCreateBinding(i),u===0&&Pe("Can't create IO binding."),R={handle:u,outputPreferredLocations:k,outputPreferredLocationsEncoded:k.map(C=>C==="ml-tensor-cpu-output"?"ml-tensor":C).map(C=>Ss(C))}),pr.set(i,[i,c,m,R,b,!1]),[i,v,I,z,S]}catch(g){throw c.forEach(y=>n._OrtFree(y)),m.forEach(y=>n._OrtFree(y)),u!==0&&n._OrtReleaseBinding(u)!==0&&Pe("Can't release IO binding."),i!==0&&n._OrtReleaseSession(i)!==0&&Pe("Can't release session."),g}finally{n._free(r),s!==0&&n._OrtReleaseSessionOptions(s)!==0&&Pe("Can't release session options."),d.forEach(g=>n._free(g)),n.unmountExternalData?.()}},ho=e=>{let t=Ue(),r=pr.get(e);if(!r)throw new Error(`cannot release session. invalid session id: ${e}`);let[a,n,i,s,u]=r;s&&(u&&t._OrtClearBoundOutputs(s.handle)!==0&&Pe("Can't clear bound outputs."),t._OrtReleaseBinding(s.handle)!==0&&Pe("Can't release IO binding.")),t.jsepOnReleaseSession?.(e),t.webnnOnReleaseSession?.(e),t.webgpuOnReleaseSession?.(e),n.forEach(d=>t._OrtFree(d)),i.forEach(d=>t._OrtFree(d)),t._OrtReleaseSession(a)!==0&&Pe("Can't release session."),pr.delete(e)},Ca=new Map,Ac=1,zr=new Map,lg=e=>{let t=Ue(),r=t._malloc(e.byteLength);if(r===0)throw new Error(`Can't create a LoRA adapter. failed to allocate a buffer of size ${e.byteLength}.`);try{t.HEAPU8.set(e,r);let a=t._OrtCreateLoraAdapter(r,e.byteLength);a===0&&Pe("Can't create a LoRA adapter.");let n=Ac++;return Ca.set(n,a),n}finally{t._free(r)}},dg=e=>{let t=Ue(),r=Ca.get(e);if(r===void 0)throw new Error(`cannot release LoRA adapter. invalid adapter id: ${e}`);if(zr.has(e))throw new Error(`cannot release LoRA adapter. the adapter is used by a run in progress. adapter id: ${e}`);t._OrtReleaseLoraAdapter(r)!==0&&Pe("Can't release LoRA adapter."),Ca.delete(e)},bs=async(e,t,r,a,n,i,s=!1)=>{if(!e){t.push(0);return}let u=Ue(),d=u.PTR_SIZE,c=e[0],m=e[1],g=e[3],y=g,b,v;if(c==="string"&&(g==="gpu-buffer"||g==="ml-tensor"))throw new Error("String tensor is not supported on GPU.");if(s&&g!=="gpu-buffer")throw new Error(`External buffer must be provided for input/output index ${i} when enableGraphCapture is true.`);if(g==="gpu-buffer"){let S=e[2].gpuBuffer;v=Dr(Or(c),m);{let k=u.jsepRegisterBuffer;if(!k)throw new Error('Tensor location "gpu-buffer" is not supported without using WebGPU.');b=k(a,i,S,v)}}else if(g==="ml-tensor"){let S=e[2].mlTensor;v=Dr(Or(c),m);let k=u.webnnRegisterMLTensor;if(!k)throw new Error('Tensor location "ml-tensor" is not supported without using WebNN.');b=k(a,S,Or(c),m)}else{let S=e[2];if(Array.isArray(S)){v=d*S.length,b=u._malloc(v),r.push(b);for(let k=0;k<S.length;k++){if(typeof S[k]!="string")throw new TypeError(`tensor data at index ${k} is not a string`);u.setValue(b+k*d,Ut(S[k],r),"*")}}else{let k=u.webnnIsGraphInput,R=u.webnnIsGraphOutput;if(c!=="string"&&k&&R){let C=u.UTF8ToString(n);if(k(a,C)||R(a,C)){let D=Or(c);v=Dr(D,m),y="ml-tensor";let M=u.webnnCreateTemporaryTensor,N=u.webnnUploadTensor;if(!M||!N)throw new Error('Tensor location "ml-tensor" is not supported without using WebNN.');let T=await M(a,D,m);N(T,new Uint8Array(S.buffer,S.byteOffset,S.byteLength)),b=T}else v=S.byteLength,b=u._malloc(v),r.push(b),u.HEAPU8.set(new Uint8Array(S.buffer,S.byteOffset,v),b)}else v=S.byteLength,b=u._malloc(v),r.push(b),u.HEAPU8.set(new Uint8Array(S.buffer,S.byteOffset,v),b)}}let I=u.stackSave(),z=u.stackAlloc(4*m.length);try{m.forEach((k,R)=>u.setValue(z+R*d,k,d===4?"i32":"i64"));let S=u._OrtCreateTensor(Or(c),b,v,z,m.length,Ss(y));S===0&&Pe(`Can't create tensor for input/output. session=${a}, index=${i}.`),t.push(S)}finally{u.stackRestore(I)}},go=async(e,t,r,a,n,i,s=[])=>{let u=Ue(),d=u.PTR_SIZE,c=pr.get(e);if(!c)throw new Error(`cannot run inference. invalid session id: ${e}`);let m=c[0],g=c[1],y=c[2],b=c[3],v=c[4],I=c[5],z=[];if(s.length>0){if(b)throw new Error("LoRA adapters are not supported for a session that uses IO binding, e.g. when an output is preferred to be on GPU, or when the WebNN execution provider produces an output.");for(let ee of s){let L=Ca.get(ee);if(L===void 0)throw new Error(`cannot run inference. invalid LoRA adapter id: ${ee}`);z.push(L)}}let S=t.length,k=a.length,R=0,C=[],D=[],M=[],N=[],T=[],K=u.stackSave(),X=u.stackAlloc(S*d),oe=u.stackAlloc(S*d),ne=u.stackAlloc(k*d),H=u.stackAlloc(k*d);try{for(let Y of s)zr.set(Y,(zr.get(Y)??0)+1);[R,C]=uf(i,z),fr("wasm prepareInputOutputTensor");for(let Y=0;Y<S;Y++)await bs(r[Y],D,N,e,g[t[Y]],t[Y],v);for(let Y=0;Y<k;Y++)await bs(n[Y],M,N,e,y[a[Y]],S+a[Y],v);mr("wasm prepareInputOutputTensor");for(let Y=0;Y<S;Y++)u.setValue(X+Y*d,D[Y],"*"),u.setValue(oe+Y*d,g[t[Y]],"*");for(let Y=0;Y<k;Y++)u.setValue(ne+Y*d,M[Y],"*"),u.setValue(H+Y*d,y[a[Y]],"*");if(b&&!I){let{handle:Y,outputPreferredLocations:Te,outputPreferredLocationsEncoded:me}=b;if(g.length!==S)throw new Error(`input count from feeds (${S}) is expected to be always equal to model's input count (${g.length}).`);fr("wasm bindInputsOutputs");for(let _e=0;_e<S;_e++){let j=t[_e];await u._OrtBindInput(Y,g[j],D[_e])!==0&&Pe(`Can't bind input[${_e}] for session=${e}.`)}for(let _e=0;_e<k;_e++){let j=a[_e];n[_e]?.[3]?(T.push(M[_e]),u._OrtBindOutput(Y,y[j],M[_e],0)!==0&&Pe(`Can't bind pre-allocated output[${_e}] for session=${e}.`)):u._OrtBindOutput(Y,y[j],0,me[j])!==0&&Pe(`Can't bind output[${_e}] to ${Te[_e]} for session=${e}.`)}mr("wasm bindInputsOutputs"),pr.set(e,[m,g,y,b,v,!0])}u.jsepOnRunStart?.(m),u.webnnOnRunStart?.(m);let ee;b?ee=await u._OrtRunWithBinding(m,b.handle,k,ne,R):ee=await u._OrtRun(m,oe,X,S,H,k,ne,R),ee!==0&&Pe("failed to call OrtRun().");let L=[],Q=[];fr("wasm ProcessOutputTensor");for(let Y=0;Y<k;Y++){let Te=Number(u.getValue(ne+Y*d,"*"));if(Te===M[Y]||T.includes(M[Y])){L.push(n[Y]),Te!==M[Y]&&u._OrtReleaseTensor(Te)!==0&&Pe("Can't release tensor.");continue}let me=u.stackSave(),_e=u.stackAlloc(4*d),j=!1,ie,re=0;try{u._OrtGetTensorData(Te,_e,_e+d,_e+2*d,_e+3*d)!==0&&Pe(`Can't access output tensor data on index ${Y}.`);let se=d===4?"i32":"i64",Ge=Number(u.getValue(_e,se));re=u.getValue(_e+d,"*");let ht=u.getValue(_e+d*2,"*"),Qe=Number(u.getValue(_e+d*3,se)),Ke=[];for(let He=0;He<Qe;He++)Ke.push(Number(u.getValue(ht+He*d,se)));u._OrtFree(ht)!==0&&Pe("Can't free memory for tensor dims.");let nt=Ke.reduce((He,Re)=>He*Re,1);ie=tr(Ge);let gt=b?.outputPreferredLocations[a[Y]];if(ie==="string"){if(gt==="gpu-buffer"||gt==="ml-tensor")throw new Error("String tensor is not supported on GPU.");let He=[];for(let Re=0;Re<nt;Re++){let ct=u.getValue(re+Re*d,"*"),_t=u.getValue(re+(Re+1)*d,"*"),Fe=Re===nt-1?void 0:_t-ct;He.push(u.UTF8ToString(ct,Fe))}L.push([ie,Ke,He,"cpu"])}else if(gt==="gpu-buffer"&&nt>0){let He=u.jsepGetBuffer;if(!He)throw new Error('preferredLocation "gpu-buffer" is not supported without using WebGPU.');let Re=He(re),ct=Dr(Ge,nt);if(ct===void 0||!Ys(ie))throw new Error(`Unsupported data type: ${ie}`);j=!0,L.push([ie,Ke,{gpuBuffer:Re,download:u.jsepCreateDownloader(Re,ct,ie),dispose:()=>{u._OrtReleaseTensor(Te)!==0&&Pe("Can't release tensor.")}},"gpu-buffer"])}else if(gt==="ml-tensor"&&nt>0){let He=u.webnnEnsureTensor,Re=u.webnnIsGraphInputOutputTypeSupported;if(!He||!Re)throw new Error('preferredLocation "ml-tensor" is not supported without using WebNN.');if(Dr(Ge,nt)===void 0||!Xs(ie))throw new Error(`Unsupported data type: ${ie}`);if(!Re(e,ie,!1))throw new Error(`preferredLocation "ml-tensor" for ${ie} output is not supported by current WebNN Context.`);let ct=await He(e,re,Ge,Ke,!1);j=!0,L.push([ie,Ke,{mlTensor:ct,download:u.webnnCreateMLTensorDownloader(re,ie),dispose:()=>{u.webnnReleaseTensorId(re),u._OrtReleaseTensor(Te)}},"ml-tensor"])}else if(gt==="ml-tensor-cpu-output"&&nt>0){let He=u.webnnCreateMLTensorDownloader(re,ie)(),Re=L.length;j=!0,Q.push((async()=>{let ct=[Re,await He];return u.webnnReleaseTensorId(re),u._OrtReleaseTensor(Te),ct})()),L.push([ie,Ke,[],"cpu"])}else{let He=Un(ie),Re=new He(nt);new Uint8Array(Re.buffer,Re.byteOffset,Re.byteLength).set(u.HEAPU8.subarray(re,re+Re.byteLength)),L.push([ie,Ke,Re,"cpu"])}}finally{u.stackRestore(me),ie==="string"&&re&&u._free(re),j||u._OrtReleaseTensor(Te)}}b&&!v&&(u._OrtClearBoundOutputs(b.handle)!==0&&Pe("Can't clear bound outputs."),pr.set(e,[m,g,y,b,v,!1]));for(let[Y,Te]of await Promise.all(Q))L[Y][2]=Te;return mr("wasm ProcessOutputTensor"),L}finally{u.webnnOnRunEnd?.(m),u.stackRestore(K),D.forEach(ee=>u._OrtReleaseTensor(ee)),M.forEach(ee=>u._OrtReleaseTensor(ee)),N.forEach(ee=>u._free(ee)),R!==0&&u._OrtReleaseRunOptions(R),C.forEach(ee=>u._free(ee));for(let ee of s){let L=zr.get(ee)-1;L===0?zr.delete(ee):zr.set(ee,L)}}},_o=e=>{let t=Ue(),r=pr.get(e);if(!r)throw new Error("invalid session id");let a=r[0],n=t._OrtEndProfiling(a);n===0&&Pe("Can't get an profile file name."),t._OrtFree(n)},yo=e=>{let t=[];for(let r of e){let a=r[2];!Array.isArray(a)&&"buffer"in a&&t.push(a.buffer)}return t}}),wo=Z(()=>{"use strict";xt(),pg(),Ur(),js(),Qs(),Zt=()=>!!Xe.wasm.proxy&&typeof document<"u",Qr=!1,Aa=!1,Ra=!1,zn=new Map,Cr=(e,t)=>{let r=zn.get(e);r?r.push(t):zn.set(e,[t])},Ar=()=>{if(Qr||!Aa||Ra||!Et)throw new Error("worker not ready")},Rc=e=>{switch(e.data.type){case"init-wasm":Qr=!1,e.data.err?(Ra=!0,$s[1](e.data.err)):(Aa=!0,$s[0]()),In&&(URL.revokeObjectURL(In),In=void 0);break;case"init-ep":case"copy-from":case"create":case"release":case"run":case"end-profiling":{let t=zn.get(e.data.type);e.data.err?t.shift()[1](e.data.err):t.shift()[0](e.data.out);break}default:}},cg=async()=>{if(!Aa){if(Qr)throw new Error("multiple calls to 'initWasm()' detected.");if(Ra)throw new Error("previous call to 'initWasm()' failed.");if(Qr=!0,Zt())return new Promise((e,t)=>{Et?.terminate(),sf().then(([r,a])=>{try{Et=a,Et.onerror=i=>t(i),Et.onmessage=Rc,$s=[e,t];let n={type:"init-wasm",in:Xe};!n.in.wasm.wasmPaths&&(r||ks)&&(n.in.wasm.wasmPaths={wasm:new URL("ort-wasm-simd-threaded.jsep.wasm",Lt.url).href}),Et.postMessage(n),In=r}catch(n){t(n)}},t)});try{await Ks(Xe.wasm),await co(Xe),Aa=!0}catch(e){throw Ra=!0,e}finally{Qr=!1}}},fg=async e=>{if(Zt())return Ar(),new Promise((t,r)=>{Cr("init-ep",[t,r]);let a={type:"init-ep",in:{epName:e,env:Xe}};Et.postMessage(a)});await fo(Xe,e)},mg=async e=>Zt()?(Ar(),new Promise((t,r)=>{Cr("copy-from",[t,r]);let a={type:"copy-from",in:{buffer:e}};Et.postMessage(a,[e.buffer])})):Pn(e),hg=async(e,t)=>{if(Zt()){if(t?.preferredOutputLocation)throw new Error('session option "preferredOutputLocation" is not supported for proxy.');return Ar(),new Promise((r,a)=>{Cr("create",[r,a]);let n={type:"create",in:{model:e,options:{...t}}},i=[];e instanceof Uint8Array&&i.push(e.buffer),Et.postMessage(n,i)})}else return mo(e,t)},gg=async e=>{if(Zt())return Ar(),new Promise((t,r)=>{Cr("release",[t,r]);let a={type:"release",in:e};Et.postMessage(a)});ho(e)},_g=async e=>{if(Zt())throw new Error("LoRA adapter is not supported for proxy.");let t=typeof e=="string"?await Ln(e):e;return lg(t)},yg=async e=>{if(Zt())throw new Error("LoRA adapter is not supported for proxy.");dg(e)},wg=async(e,t,r,a,n,i,s)=>{if(Zt()){if(s.length>0)throw new Error("LoRA adapter is not supported for proxy.");if(r.some(u=>u[3]!=="cpu"))throw new Error("input tensor on GPU is not supported for proxy.");if(n.some(u=>u))throw new Error("pre-allocated output tensor is not supported for proxy.");return Ar(),new Promise((u,d)=>{Cr("run",[u,d]);let c=r,m={type:"run",in:{sessionId:e,inputIndices:t,inputs:c,outputIndices:a,options:i}};Et.postMessage(m,yo(c))})}else return go(e,t,r,a,n,i,s)},vg=async e=>{if(Zt())return Ar(),new Promise((t,r)=>{Cr("end-profiling",[t,r]);let a={type:"end-profiling",in:e};Et.postMessage(a)});_o(e)}}),bg=Z(()=>{"use strict";xt(),wo(),vo=class{async loadAdapter(e){$t(),this.adapterId=await _g(e),mt()}async dispose(){return yg(this.adapterId)}}}),y1=Z(()=>{"use strict";xt(),bg(),wo(),ge(),Hs(),Qs(),xs=(e,t)=>{switch(e.location){case"cpu":return[e.type,e.dims,e.data,"cpu"];case"gpu-buffer":return[e.type,e.dims,{gpuBuffer:e.gpuBuffer},"gpu-buffer"];case"ml-tensor":return[e.type,e.dims,{mlTensor:e.mlTensor},"ml-tensor"];default:throw new Error(`invalid data location: ${e.location} for ${t()}`)}},Oc=e=>{switch(e[3]){case"cpu":return new Ft(e[0],e[2],e[1]);case"gpu-buffer":{let t=e[0];if(!Ys(t))throw new Error(`not supported data type: ${t} for deserializing GPU tensor`);let{gpuBuffer:r,download:a,dispose:n}=e[2];return Ft.fromGpuBuffer(r,{dataType:t,dims:e[1],download:a,dispose:n})}case"ml-tensor":{let t=e[0];if(!Xs(t))throw new Error(`not supported data type: ${t} for deserializing MLTensor tensor`);let{mlTensor:r,download:a,dispose:n}=e[2];return Ft.fromMLTensor(r,{dataType:t,dims:e[1],download:a,dispose:n})}default:throw new Error(`invalid data location: ${e[3]}`)}},$g=class{async fetchModelAndCopyToWasmMemory(e){return mg(await Ln(e))}async loadModel(e,t){$t();let r;typeof e=="string"?r=await this.fetchModelAndCopyToWasmMemory(e):r=e,[this.sessionId,this.inputNames,this.outputNames,this.inputMetadata,this.outputMetadata]=await hg(r,t),mt()}async dispose(){return gg(this.sessionId)}async run(e,t,r,a=[]){$t();let n=a.map(b=>{if(!(b instanceof vo))throw new Error("LoRA adapter was not created by the WebAssembly backend.");return b.adapterId}),i=[],s=[];Object.entries(e).forEach(b=>{let v=b[0],I=b[1],z=this.inputNames.indexOf(v);if(z===-1)throw new Error(`invalid input '${v}'`);i.push(I),s.push(z)});let u=[],d=[];Object.entries(t).forEach(b=>{let v=b[0],I=b[1],z=this.outputNames.indexOf(v);if(z===-1)throw new Error(`invalid output '${v}'`);u.push(I),d.push(z)});let c=i.map((b,v)=>xs(b,()=>`input "${this.inputNames[s[v]]}"`)),m=u.map((b,v)=>b?xs(b,()=>`output "${this.outputNames[d[v]]}"`):null),g=await wg(this.sessionId,s,c,d,m,r,n),y={};for(let b=0;b<g.length;b++)y[this.outputNames[d[b]]]=u[b]??Oc(g[b]);return mt(),y}startProfiling(){}endProfiling(){vg(this.sessionId)}}}),w1=Z(()=>{"use strict";xg=e=>{if(e?.epContextDataRead)throw new Error('session option "epContextDataRead" is not supported by ONNX Runtime Web')}}),kg={};ra(kg,{OnnxruntimeWebAssemblyBackend:()=>Ps,initializeFlags:()=>Ns,wasmBackend:()=>Sg});v1=Z(()=>{"use strict";xt(),bg(),wo(),y1(),w1(),Ns=()=>{(typeof Xe.wasm.initTimeout!="number"||Xe.wasm.initTimeout<0)&&(Xe.wasm.initTimeout=0);let e=Xe.wasm.simd;if(typeof e!="boolean"&&e!==void 0&&e!=="fixed"&&e!=="relaxed"&&(console.warn(`Property "env.wasm.simd" is set to unknown value "${e}". Reset it to \`false\` and ignore SIMD feature checking.`),Xe.wasm.simd=!1),typeof Xe.wasm.proxy!="boolean"&&(Xe.wasm.proxy=!1),typeof Xe.wasm.trace!="boolean"&&(Xe.wasm.trace=!1),typeof Xe.wasm.numThreads!="number"||!Number.isInteger(Xe.wasm.numThreads)||Xe.wasm.numThreads<=0)if(typeof self<"u"&&!self.crossOriginIsolated)Xe.wasm.numThreads=1;else{let t=typeof navigator>"u"?a_("node:os").cpus().length:navigator.hardwareConcurrency;Xe.wasm.numThreads=Math.min(4,Math.ceil((t||1)/2))}},Ps=class{async init(e){Ns(),await cg(),await fg(e)}async createInferenceSessionHandler(e,t){xg(t);let r=new $g;return await r.loadModel(e,t),r}async createLoraAdapterHandler(e){let t=new vo;return await t.loadAdapter(e),t}},Sg=new Ps});xt();xt();xt();b1="1.31.1",$1=Jc;{let e=(v1(),Na(kg)).wasmBackend;Br("webgpu",e,5),Br("webnn",e,5),Br("cpu",e,10),Br("wasm",e,10)}Object.defineProperty(Xe.versions,"web",{value:b1,enumerable:!0});});var x1=Object.defineProperty,Ag=e=>{throw TypeError(e)},k1=(e,t,r)=>t in e?x1(e,t,{enumerable:!0,configurable:!0,writable:!0,value:r}):e[t]=r,La=(e,t,r)=>k1(e,typeof t!="symbol"?t+"":t,r),xo=(e,t,r)=>t.has(e)||Ag("Cannot "+r),Ae=(e,t,r)=>(xo(e,t,"read from private field"),r?r.call(e):t.get(e)),_r=(e,t,r)=>t.has(e)?Ag("Cannot add the same private member more than once"):t instanceof WeakSet?t.add(e):t.set(e,r),yr=(e,t,r,a)=>(xo(e,t,"write to private field"),a?a.call(e,r):t.set(e,r),r),S1=(e,t,r)=>(xo(e,t,"access private method"),r),Fn,ar,pt,qn,aa,ir,kt,bo,Rg,Ig="./tts-assets",Wn="https://cdn.jsdelivr.net/npm/onnxruntime-web@1.22.0/dist/",zg="https://cdn.jsdelivr.net/npm/@diffusionstudio/piper-wasm@1.0.0/build/piper_phonemize",E1={"ar_JO-kareem-low":"ar/ar_JO/kareem/low/ar_JO-kareem-low.onnx","ar_JO-kareem-medium":"ar/ar_JO/kareem/medium/ar_JO-kareem-medium.onnx","ca_ES-upc_ona-medium":"ca/ca_ES/upc_ona/medium/ca_ES-upc_ona-medium.onnx","ca_ES-upc_ona-x_low":"ca/ca_ES/upc_ona/x_low/ca_ES-upc_ona-x_low.onnx","ca_ES-upc_pau-x_low":"ca/ca_ES/upc_pau/x_low/ca_ES-upc_pau-x_low.onnx","cs_CZ-jirka-low":"cs/cs_CZ/jirka/low/cs_CZ-jirka-low.onnx","cs_CZ-jirka-medium":"cs/cs_CZ/jirka/medium/cs_CZ-jirka-medium.onnx","da_DK-talesyntese-medium":"da/da_DK/talesyntese/medium/da_DK-talesyntese-medium.onnx","de_DE-eva_k-x_low":"de/de_DE/eva_k/x_low/de_DE-eva_k-x_low.onnx","de_DE-karlsson-low":"de/de_DE/karlsson/low/de_DE-karlsson-low.onnx","de_DE-kerstin-low":"de/de_DE/kerstin/low/de_DE-kerstin-low.onnx","de_DE-mls-medium":"de/de_DE/mls/medium/de_DE-mls-medium.onnx","de_DE-pavoque-low":"de/de_DE/pavoque/low/de_DE-pavoque-low.onnx","de_DE-ramona-low":"de/de_DE/ramona/low/de_DE-ramona-low.onnx","de_DE-thorsten-high":"voices/de_DE-thorsten-high.onnx","de_DE-thorsten-low":"de/de_DE/thorsten/low/de_DE-thorsten-low.onnx","de_DE-thorsten-medium":"voices/de_DE-thorsten-medium.onnx","de_DE-thorsten_emotional-medium":"de/de_DE/thorsten_emotional/medium/de_DE-thorsten_emotional-medium.onnx","el_GR-rapunzelina-low":"el/el_GR/rapunzelina/low/el_GR-rapunzelina-low.onnx","en_GB-alan-low":"en/en_GB/alan/low/en_GB-alan-low.onnx","en_GB-alan-medium":"en/en_GB/alan/medium/en_GB-alan-medium.onnx","en_GB-alba-medium":"en/en_GB/alba/medium/en_GB-alba-medium.onnx","en_GB-aru-medium":"en/en_GB/aru/medium/en_GB-aru-medium.onnx","en_GB-cori-high":"voices/en_GB-cori-high.onnx","en_GB-cori-medium":"voices/en_GB-cori-medium.onnx","en_GB-jenny_dioco-medium":"en/en_GB/jenny_dioco/medium/en_GB-jenny_dioco-medium.onnx","en_GB-northern_english_male-medium":"en/en_GB/northern_english_male/medium/en_GB-northern_english_male-medium.onnx","en_GB-semaine-medium":"en/en_GB/semaine/medium/en_GB-semaine-medium.onnx","en_GB-vctk-medium":"en/en_GB/vctk/medium/en_GB-vctk-medium.onnx","en_US-amy-low":"en/en_US/amy/low/en_US-amy-low.onnx","en_US-amy-medium":"en/en_US/amy/medium/en_US-amy-medium.onnx","en_US-arctic-medium":"en/en_US/arctic/medium/en_US-arctic-medium.onnx","en_US-danny-low":"en/en_US/danny/low/en_US-danny-low.onnx","en_US-hfc_female-medium":"en/en_US/hfc_female/medium/en_US-hfc_female-medium.onnx","en_US-hfc_male-medium":"en/en_US/hfc_male/medium/en_US-hfc_male-medium.onnx","en_US-joe-medium":"en/en_US/joe/medium/en_US-joe-medium.onnx","en_US-kathleen-low":"en/en_US/kathleen/low/en_US-kathleen-low.onnx","en_US-kristin-medium":"en/en_US/kristin/medium/en_US-kristin-medium.onnx","en_US-kusal-medium":"en/en_US/kusal/medium/en_US-kusal-medium.onnx","en_US-l2arctic-medium":"en/en_US/l2arctic/medium/en_US-l2arctic-medium.onnx","en_US-lessac-high":"en/en_US/lessac/high/en_US-lessac-high.onnx","en_US-lessac-low":"en/en_US/lessac/low/en_US-lessac-low.onnx","en_US-lessac-medium":"en/en_US/lessac/medium/en_US-lessac-medium.onnx","en_US-libritts-high":"en/en_US/libritts/high/en_US-libritts-high.onnx","en_US-libritts_r-medium":"en/en_US/libritts_r/medium/en_US-libritts_r-medium.onnx","en_US-ljspeech-high":"en/en_US/ljspeech/high/en_US-ljspeech-high.onnx","en_US-ljspeech-medium":"en/en_US/ljspeech/medium/en_US-ljspeech-medium.onnx","en_US-ryan-high":"en/en_US/ryan/high/en_US-ryan-high.onnx","en_US-ryan-low":"en/en_US/ryan/low/en_US-ryan-low.onnx","en_US-ryan-medium":"en/en_US/ryan/medium/en_US-ryan-medium.onnx","es_ES-carlfm-x_low":"es/es_ES/carlfm/x_low/es_ES-carlfm-x_low.onnx","es_ES-davefx-medium":"es/es_ES/davefx/medium/es_ES-davefx-medium.onnx","es_ES-mls_10246-low":"es/es_ES/mls_10246/low/es_ES-mls_10246-low.onnx","es_ES-mls_9972-low":"es/es_ES/mls_9972/low/es_ES-mls_9972-low.onnx","es_ES-sharvard-medium":"es/es_ES/sharvard/medium/es_ES-sharvard-medium.onnx","es_MX-ald-medium":"es/es_MX/ald/medium/es_MX-ald-medium.onnx","es_MX-claude-high":"es/es_MX/claude/high/es_MX-claude-high.onnx","fa_IR-amir-medium":"fa/fa_IR/amir/medium/fa_IR-amir-medium.onnx","fa_IR-gyro-medium":"fa/fa_IR/gyro/medium/fa_IR-gyro-medium.onnx","fi_FI-harri-low":"fi/fi_FI/harri/low/fi_FI-harri-low.onnx","fi_FI-harri-medium":"fi/fi_FI/harri/medium/fi_FI-harri-medium.onnx","fr_FR-gilles-low":"fr/fr_FR/gilles/low/fr_FR-gilles-low.onnx","fr_FR-mls-medium":"fr/fr_FR/mls/medium/fr_FR-mls-medium.onnx","fr_FR-mls_1840-low":"fr/fr_FR/mls_1840/low/fr_FR-mls_1840-low.onnx","fr_FR-siwis-low":"fr/fr_FR/siwis/low/fr_FR-siwis-low.onnx","fr_FR-siwis-medium":"fr/fr_FR/siwis/medium/fr_FR-siwis-medium.onnx","fr_FR-tom-medium":"fr/fr_FR/tom/medium/fr_FR-tom-medium.onnx","fr_FR-upmc-medium":"fr/fr_FR/upmc/medium/fr_FR-upmc-medium.onnx","hu_HU-anna-medium":"hu/hu_HU/anna/medium/hu_HU-anna-medium.onnx","hu_HU-berta-medium":"hu/hu_HU/berta/medium/hu_HU-berta-medium.onnx","hu_HU-imre-medium":"hu/hu_HU/imre/medium/hu_HU-imre-medium.onnx","is_IS-bui-medium":"is/is_IS/bui/medium/is_IS-bui-medium.onnx","is_IS-salka-medium":"is/is_IS/salka/medium/is_IS-salka-medium.onnx","is_IS-steinn-medium":"is/is_IS/steinn/medium/is_IS-steinn-medium.onnx","is_IS-ugla-medium":"is/is_IS/ugla/medium/is_IS-ugla-medium.onnx","it_IT-riccardo-x_low":"it/it_IT/riccardo/x_low/it_IT-riccardo-x_low.onnx","ka_GE-natia-medium":"ka/ka_GE/natia/medium/ka_GE-natia-medium.onnx","kk_KZ-iseke-x_low":"kk/kk_KZ/iseke/x_low/kk_KZ-iseke-x_low.onnx","kk_KZ-issai-high":"kk/kk_KZ/issai/high/kk_KZ-issai-high.onnx","kk_KZ-raya-x_low":"kk/kk_KZ/raya/x_low/kk_KZ-raya-x_low.onnx","lb_LU-marylux-medium":"lb/lb_LU/marylux/medium/lb_LU-marylux-medium.onnx","ne_NP-google-medium":"ne/ne_NP/google/medium/ne_NP-google-medium.onnx","ne_NP-google-x_low":"ne/ne_NP/google/x_low/ne_NP-google-x_low.onnx","nl_BE-nathalie-medium":"nl/nl_BE/nathalie/medium/nl_BE-nathalie-medium.onnx","nl_BE-nathalie-x_low":"nl/nl_BE/nathalie/x_low/nl_BE-nathalie-x_low.onnx","nl_BE-rdh-medium":"nl/nl_BE/rdh/medium/nl_BE-rdh-medium.onnx","nl_BE-rdh-x_low":"nl/nl_BE/rdh/x_low/nl_BE-rdh-x_low.onnx","nl_NL-mls-medium":"nl/nl_NL/mls/medium/nl_NL-mls-medium.onnx","nl_NL-mls_5809-low":"nl/nl_NL/mls_5809/low/nl_NL-mls_5809-low.onnx","nl_NL-mls_7432-low":"nl/nl_NL/mls_7432/low/nl_NL-mls_7432-low.onnx","no_NO-talesyntese-medium":"no/no_NO/talesyntese/medium/no_NO-talesyntese-medium.onnx","pl_PL-darkman-medium":"pl/pl_PL/darkman/medium/pl_PL-darkman-medium.onnx","pl_PL-gosia-medium":"pl/pl_PL/gosia/medium/pl_PL-gosia-medium.onnx","pl_PL-mc_speech-medium":"pl/pl_PL/mc_speech/medium/pl_PL-mc_speech-medium.onnx","pl_PL-mls_6892-low":"pl/pl_PL/mls_6892/low/pl_PL-mls_6892-low.onnx","pt_BR-edresson-low":"pt/pt_BR/edresson/low/pt_BR-edresson-low.onnx","pt_BR-faber-medium":"pt/pt_BR/faber/medium/pt_BR-faber-medium.onnx","pt_PT-tug\xE3o-medium":"pt/pt_PT/tug\xE3o/medium/pt_PT-tug\xE3o-medium.onnx","ro_RO-mihai-medium":"ro/ro_RO/mihai/medium/ro_RO-mihai-medium.onnx","ru_RU-denis-medium":"ru/ru_RU/denis/medium/ru_RU-denis-medium.onnx","ru_RU-dmitri-medium":"ru/ru_RU/dmitri/medium/ru_RU-dmitri-medium.onnx","ru_RU-irina-medium":"ru/ru_RU/irina/medium/ru_RU-irina-medium.onnx","ru_RU-ruslan-medium":"ru/ru_RU/ruslan/medium/ru_RU-ruslan-medium.onnx","sk_SK-lili-medium":"sk/sk_SK/lili/medium/sk_SK-lili-medium.onnx","sl_SI-artur-medium":"sl/sl_SI/artur/medium/sl_SI-artur-medium.onnx","sr_RS-serbski_institut-medium":"sr/sr_RS/serbski_institut/medium/sr_RS-serbski_institut-medium.onnx","sv_SE-nst-medium":"sv/sv_SE/nst/medium/sv_SE-nst-medium.onnx","sw_CD-lanfrica-medium":"sw/sw_CD/lanfrica/medium/sw_CD-lanfrica-medium.onnx","tr_TR-dfki-medium":"tr/tr_TR/dfki/medium/tr_TR-dfki-medium.onnx","tr_TR-fahrettin-medium":"tr/tr_TR/fahrettin/medium/tr_TR-fahrettin-medium.onnx","tr_TR-fettah-medium":"tr/tr_TR/fettah/medium/tr_TR-fettah-medium.onnx","uk_UA-lada-x_low":"uk/uk_UA/lada/x_low/uk_UA-lada-x_low.onnx","uk_UA-ukrainian_tts-medium":"uk/uk_UA/ukrainian_tts/medium/uk_UA-ukrainian_tts-medium.onnx","vi_VN-25hours_single-low":"vi/vi_VN/25hours_single/low/vi_VN-25hours_single-low.onnx","vi_VN-vais1000-medium":"vi/vi_VN/vais1000/medium/vi_VN-vais1000-medium.onnx","vi_VN-vivos-x_low":"vi/vi_VN/vivos/x_low/vi_VN-vivos-x_low.onnx","zh_CN-huayan-medium":"zh/zh_CN/huayan/medium/zh_CN-huayan-medium.onnx","zh_CN-huayan-x_low":"zh/zh_CN/huayan/x_low/zh_CN-huayan-x_low.onnx","cy_GB-gwryw_gogleddol-medium":"cy/cy_GB/gwryw_gogleddol/medium/cy_GB-gwryw_gogleddol-medium.onnx","en_US-bryce-medium":"en/en_US/bryce/medium/en_US-bryce-medium.onnx","en_US-john-medium":"en/en_US/john/medium/en_US-john-medium.onnx","en_US-norman-medium":"en/en_US/norman/medium/en_US-norman-medium.onnx","it_IT-paola-medium":"it/it_IT/paola/medium/it_IT-paola-medium.onnx"};async function T1(e,t){if(e.match("https://huggingface.co"))try{let a=await(await navigator.storage.getDirectory()).getDirectoryHandle("piper",{create:!0}),n=e.split("/").at(-1),s=await(await a.getFileHandle(n,{create:!0})).createWritable();await s.write(t),await s.close()}catch(r){console.error(r)}}async function I1(e){if(e.match("https://huggingface.co"))try{let r=await(await navigator.storage.getDirectory()).getDirectoryHandle("piper",{create:!0}),a=e.split("/").at(-1);return await(await r.getFileHandle(a)).getFile()}catch{return}}async function z1(e,t){var r;let a=await fetch(e),n=(r=a.body)==null?void 0:r.getReader(),i=+(a.headers.get("Content-Length")??0),s=0,u=[];for(;n;){let{done:d,value:c}=await n.read();if(d)break;u.push(c),s+=c.length,t?.({url:e,total:i,loaded:s})}return new Blob(u,{type:a.headers.get("Content-Type")??void 0})}function C1(e,t,r){let a=e.length,n=44,i=new DataView(new ArrayBuffer(a*t*2+n));i.setUint32(0,1179011410,!0),i.setUint32(4,i.buffer.byteLength-8,!0),i.setUint32(8,1163280727,!0),i.setUint32(12,544501094,!0),i.setUint32(16,16,!0),i.setUint16(20,1,!0),i.setUint16(22,t,!0),i.setUint32(24,r,!0),i.setUint32(28,t*2*r,!0),i.setUint16(32,t*2,!0),i.setUint16(34,16,!0),i.setUint32(36,1635017060,!0),i.setUint32(40,2*a,!0);let s=n;for(let u=0;u<a;u++){let d=e[u];d>=1?i.setInt16(s,32767,!0):d<=-1?i.setInt16(s,-32768,!0):i.setInt16(s,d*32768|0,!0),s+=2}return i.buffer}var $o={onnxWasm:Wn,piperData:`${zg}.data`,piperWasm:`${zg}.wasm`},ko=class nr{constructor({voiceId:t,progress:r,logger:a,wasmPaths:n,allowLocalModels:i,fallbackStrategy:s}){_r(this,bo),La(this,"ready",!1),La(this,"voiceId","en_US-hfc_female-medium"),La(this,"waitReady",!1),_r(this,Fn),_r(this,ar),_r(this,pt),_r(this,qn),_r(this,aa),_r(this,ir,$o),_r(this,kt);var u;return nr._instance?(a?.("Reusing session for TTS!"),nr._instance.voiceId=t??nr._instance.voiceId,yr(nr._instance,aa,r??Ae(nr._instance,aa)),nr._instance):(a?.("New session"),yr(this,kt,a),this.voiceId=t,yr(this,aa,r),this.waitReady=this.init(i,s),yr(this,ir,n??$o),(u=Ae(this,kt))==null||u.call(this,`Loaded WASMPaths at: ${JSON.stringify(Ae(this,ir))}`),nr._instance=this,this)}static async create(t){let r=new nr(t);return await r.waitReady,r}async init(t,r){var a,n,i,s;try{let{createPiperPhonemize:u}=await Promise.resolve().then(()=>(Zu(),Ku));yr(this,Fn,u);let d=await Promise.resolve().then(()=>(Tg(),Eg));yr(this,pt,d.default||d),Ae(this,pt).env.allowLocalModels=t??!0,Ae(this,pt).env.wasm.numThreads=1,await S1(this,bo,Rg).call(this,r);let c=E1[this.voiceId];if(!c)throw new Error(`Voice ID '${this.voiceId}' not found in PATH_MAP`);(a=Ae(this,kt))==null||a.call(this,`Loading model config for voice: ${this.voiceId}`);let m=await Cg(`${Ig}/${c}.json`);yr(this,ar,JSON.parse(await m.text())),(n=Ae(this,kt))==null||n.call(this,`Loading model for voice: ${this.voiceId}`);let g=await Cg(`${Ig}/${c}`,Ae(this,aa));yr(this,qn,await Ae(this,pt).InferenceSession.create(await g.arrayBuffer())),(i=Ae(this,kt))==null||i.call(this,`Successfully initialized TTS session for voice: ${this.voiceId}`),this.ready=!0}catch(u){throw(s=Ae(this,kt))==null||s.call(this,`Failed to initialize TTS session: ${u}`),new Error(`TTS Session initialization failed: ${u}`)}}async predict(t){await this.waitReady;let r=JSON.stringify([{text:t.trim()}]),a=await new Promise(async y=>{(await Ae(this,Fn).call(this,{print:v=>{y(JSON.parse(v).phoneme_ids)},printErr:v=>{throw new Error(v)},locateFile:v=>v.endsWith(".wasm")?Ae(this,ir).piperWasm:v.endsWith(".data")?Ae(this,ir).piperData:v})).callMain(["-l",Ae(this,ar).espeak.voice,"--input",r,"--espeak_data","/espeak-ng-data"])}),n=0,i=Ae(this,ar).audio.sample_rate,s=Ae(this,ar).inference.noise_scale,u=Ae(this,ar).inference.length_scale,d=Ae(this,ar).inference.noise_w,c=Ae(this,qn),m={input:new(Ae(this,pt)).Tensor("int64",a,[1,a.length]),input_lengths:new(Ae(this,pt)).Tensor("int64",[a.length]),scales:new(Ae(this,pt)).Tensor("float32",[s,u,d])};Object.keys(Ae(this,ar).speaker_id_map).length&&Object.assign(m,{sid:new(Ae(this,pt)).Tensor("int64",[n])});let{output:{data:g}}=await c.run(m);return new Blob([C1(g,1,i)],{type:"audio/x-wav"})}};Fn=new WeakMap;ar=new WeakMap;pt=new WeakMap;qn=new WeakMap;aa=new WeakMap;ir=new WeakMap;kt=new WeakMap;bo=new WeakSet;Rg=async function(e){var t,r,a,n,i;let s=e??"cdn";try{if(s==="local"){Ae(this,pt).env.wasm.wasmPaths=Ae(this,ir).onnxWasm,(t=Ae(this,kt))==null||t.call(this,"Using local WASM paths");return}if(s==="cdn"){Ae(this,pt).env.wasm.wasmPaths=Wn,(r=Ae(this,kt))==null||r.call(this,"Using CDN WASM paths");return}if(s==="auto"){try{if((await fetch(`${Wn}ort-wasm.wasm`,{method:"HEAD"})).ok)Ae(this,pt).env.wasm.wasmPaths=Wn,(a=Ae(this,kt))==null||a.call(this,"CDN available, using CDN WASM paths");else throw new Error("CDN not available")}catch(u){(n=Ae(this,kt))==null||n.call(this,`CDN failed (${u}), falling back to local WASM paths`),Ae(this,pt).env.wasm.wasmPaths=Ae(this,ir).onnxWasm}return}}catch(u){(i=Ae(this,kt))==null||i.call(this,`WASM path setup failed: ${u}`),Ae(this,pt).env.wasm.wasmPaths=Ae(this,ir).onnxWasm}};La(ko,"WASM_LOCATIONS",$o);La(ko,"_instance",null);var Og=ko;async function Cg(e,t,r=3){let a=await I1(e);if(!a){let n=null;for(let i=1;i<=r;i++)try{a=await z1(e,t),await T1(e,a);break}catch(s){if(n=s,console.warn(`Attempt ${i}/${r} failed for ${e}: ${s}`),i<r){let u=Math.pow(2,i-1)*1e3;await new Promise(d=>setTimeout(d,u))}}if(!a&&n)throw new Error(`Failed to fetch ${e} after ${r} attempts: ${n.message}`)}return a}var fillAudioCtx=null,fillSource=null,fillLastError=null,fillVolume=1,fillSpeakSerial=0,fillAssetsBase=new URL("tts-assets/",document.baseURI).href,fillPiperCache=Object.create(null);
function fillGetAudioContext(){if(!fillAudioCtx){var Ctor=window.AudioContext||window.webkitAudioContext;if(!Ctor)throw new Error("AudioContext unavailable");fillAudioCtx=new Ctor();}return fillAudioCtx;}
function fillResumeAudio(){try{var ctx=fillGetAudioContext();if(ctx.state==="suspended")ctx.resume().catch(function(){});}catch(e){}}
document.addEventListener("pointerdown",fillResumeAudio,{once:true});
document.addEventListener("keydown",fillResumeAudio,{once:true});
function fillVoiceKey(lang){return String(lang||"de").toLowerCase().startsWith("en")?"en":"de";}
function fillVoiceLocale(lang){return fillVoiceKey(lang)==="en"?"en-GB":"de-DE";}
function fillFindVoice(lang){if(!window.speechSynthesis)return null;var key=fillVoiceKey(lang);var voices=window.speechSynthesis.getVoices()||[];var preferred=key==="en"?"en-gb":"de-de";var code=function(v){return String(v.lang||"").toLowerCase().replace("_","-");};return voices.find(function(v){return code(v).startsWith(preferred);})||voices.find(function(v){return code(v).startsWith(key);})||null;}
function fillWaitForVoice(lang){return new Promise(function(resolve){var immediate=fillFindVoice(lang);if(immediate){resolve(immediate);return;}if(!window.speechSynthesis){resolve(null);return;}var done=false;var finish=function(){if(done)return;done=true;resolve(fillFindVoice(lang));};window.speechSynthesis.addEventListener("voiceschanged",finish,{once:true});setTimeout(finish,800);});}
function fillSpeakBrowser(text,lang){return new Promise(function(resolve){try{var serial=fillSpeakSerial;var voice=fillFindVoice(lang);if(!voice){resolve(false);return;}var utterance=new SpeechSynthesisUtterance(String(text));utterance.lang=voice.lang||fillVoiceLocale(lang);utterance.rate=0.95;utterance.pitch=1.05;utterance.volume=fillVolume;utterance.voice=voice;var done=false;var finish=function(ok){if(done)return;done=true;if(serial===fillSpeakSerial)window.fillTTSState=ok?"done":"error";resolve(ok);};utterance.onend=function(){finish(true);};utterance.onerror=function(){finish(false);};window.speechSynthesis.cancel();window.speechSynthesis.speak(utterance);setTimeout(function(){finish(true);},30000);}catch(e){fillLastError=String(e);resolve(false);}});}
function fillPiperVoiceId(lang){if(fillVoiceKey(lang)==="en")return window.FILL_PIPER_VOICE_EN||"en_GB-cori-high";return window.FILL_PIPER_VOICE_DE||"de_DE-thorsten-high";}
function fillLoadPiper(lang){var key=fillVoiceKey(lang);if(fillPiperCache[key])return fillPiperCache[key];try{if(typeof Og!="undefined")Og._instance=null;}catch(e){}var promise=Og.create({voiceId:fillPiperVoiceId(lang),allowLocalModels:true,fallbackStrategy:"local",wasmPaths:{onnxWasm:fillAssetsBase+"ort/",piperData:fillAssetsBase+"piper_phonemize.data",piperWasm:fillAssetsBase+"piper_phonemize.wasm"},logger:function(msg){console.log("[FillTTS]",msg);}}).catch(function(err){fillLastError=String(err);console.error("[FillTTS] init failed",err);delete fillPiperCache[key];throw err;});fillPiperCache[key]=promise;return promise;}
async function fillPiperAudio(text,lang){var serial=fillSpeakSerial;fillResumeAudio();var audioData=await(await(await fillLoadPiper(lang)).predict(String(text))).arrayBuffer();if(serial!==fillSpeakSerial)return false;var ctx=fillGetAudioContext();var buffer=await ctx.decodeAudioData(audioData);if(serial!==fillSpeakSerial)return false;if(fillSource){try{fillSource.stop();}catch(e){}}var source=ctx.createBufferSource();source.buffer=buffer;var gain=ctx.createGain();gain.gain.value=fillVolume;source.connect(gain);gain.connect(ctx.destination);source.onended=function(){if(serial===fillSpeakSerial&&fillSource===source){fillSource=null;window.fillTTSState="done";}};source.start();fillSource=source;return true;}
async function fillSpeak(text,lang,volume){if(!text||!String(text).trim())return false;var serial=++fillSpeakSerial;window.fillTTSState="loading";fillVolume=Number(volume);if(!isFinite(fillVolume))fillVolume=1;fillVolume=Math.max(0,Math.min(1,fillVolume));try{fillResumeAudio();var piperTried=false;if(window.FILL_PIPER_ENABLED!==false&&window.FILL_PIPER_PREFER===true){piperTried=true;try{var okPiper=await fillPiperAudio(text,lang);if(serial!==fillSpeakSerial){window.fillTTSState="idle";return false;}if(okPiper){if(window.fillTTSState!=="done")window.fillTTSState="speaking";return true;}}catch(piperErr){fillLastError=String(piperErr);console.warn("[FillTTS] Piper failed, trying browser voice",piperErr);}}var voice=await fillWaitForVoice(lang);if(serial!==fillSpeakSerial){window.fillTTSState="idle";return false;}if(voice&&await fillSpeakBrowser(text,lang)){if(serial===fillSpeakSerial&&window.fillTTSState!=="done")window.fillTTSState="speaking";return true;}if(serial!==fillSpeakSerial){window.fillTTSState="idle";return false;}if(window.FILL_PIPER_ENABLED===false||piperTried){window.fillTTSState="error";return false;}window.fillTTSState="loading";var ok=await fillPiperAudio(text,lang);if(serial===fillSpeakSerial&&window.fillTTSState!=="done")window.fillTTSState=ok?"speaking":"error";return ok;}catch(err){fillLastError=String(err);console.error("[FillTTS] speak failed",err);if(serial===fillSpeakSerial)window.fillTTSState="error";return false;}}
function fillStop(){fillSpeakSerial++;window.fillTTSState="idle";if(window.speechSynthesis)try{window.speechSynthesis.cancel();}catch(e){}if(fillSource){try{fillSource.stop();}catch(e){}fillSource=null;}}
function fillWarmPiper(){if(window.FILL_PIPER_ENABLED===false)return;fillWaitForVoice("de").then(function(voice){if(!voice)fillLoadPiper("de").then(function(){console.log("[FillTTS] ready");}).catch(function(){});});}
function fillPreload(){fillResumeAudio();if(window.FILL_PIPER_ENABLED===false)return;var warm=function(){window.removeEventListener("pointerdown",warm);window.removeEventListener("keydown",warm);fillWarmPiper();};window.addEventListener("pointerdown",warm);window.addEventListener("keydown",warm);}
async function fillSynthesize(text,lang){if(window.FILL_PIPER_ENABLED===false)throw new Error("Piper is disabled in this build");return(await(await fillLoadPiper(lang||"de")).predict(String(text))).size;}
window.fillTTSState="idle";window.fillTTS={speak:fillSpeak,stop:fillStop,preload:fillPreload,synthesize:fillSynthesize,lastError:function(){return fillLastError;},state:function(){return window.fillTTSState;},isReady:function(lang){if(lang){return !!fillPiperCache[fillVoiceKey(lang)];}return Object.keys(fillPiperCache).length>0;}};
console.log("[FillTTS] bridge ready");})();
/*! Bundled license information:

onnxruntime-web/dist/ort.bundle.min.mjs:
  (*!
   * ONNX Runtime Web v1.31.1
   * Copyright (c) Microsoft Corporation. All rights reserved.
   * Licensed under the MIT License.
   *)
  (**
   * @license
   * Copyright 2021 Google LLC. All Rights Reserved.
   * Licensed under the Apache License, Version 2.0 (the "License");
   * you may not use this file except in compliance with the License.
   * You may obtain a copy of the License at
   *
   * http://www.apache.org/licenses/LICENSE-2.0
   *
   * Unless required by applicable law or agreed to in writing, software
   * distributed under the License is distributed on an "AS IS" BASIS,
   * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
   * See the License for the specific language governing permissions and
   * limitations under the License.
   * =============================================================================
   *)
  (**
   * @license
   * Copyright 2020 Google LLC. All Rights Reserved.
   * Licensed under the Apache License, Version 2.0 (the "License");
   * you may not use this file except in compliance with the License.
   * You may obtain a copy of the License at
   *
   * http://www.apache.org/licenses/LICENSE-2.0
   *
   * Unless required by applicable law or agreed to in writing, software
   * distributed under the License is distributed on an "AS IS" BASIS,
   * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
   * See the License for the specific language governing permissions and
   * limitations under the License.
   * =============================================================================
   *)
  (**
   * @license
   * Copyright 2019 Google LLC. All Rights Reserved.
   * Licensed under the Apache License, Version 2.0 (the "License");
   * you may not use this file except in compliance with the License.
   * You may obtain a copy of the License at
   *
   * http://www.apache.org/licenses/LICENSE-2.0
   *
   * Unless required by applicable law or agreed to in writing, software
   * distributed under the License is distributed on an "AS IS" BASIS,
   * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
   * See the License for the specific language governing permissions and
   * limitations under the License.
   * =============================================================================
   *)
*/
