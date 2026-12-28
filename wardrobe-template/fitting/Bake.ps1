$ErrorActionPreference='Stop'
[Environment]::CurrentDirectory=(Resolve-Path "$PSScriptRoot/../..").Path
Add-Type -Path "$PSScriptRoot/Garment.cs" -ReferencedAssemblies System.Drawing.Common,System.Drawing.Primitives,System.Runtime.InteropServices,System.Private.Windows.Core,System.Private.Windows.GdiPlus
function Save-Garment($id,$rows){
    $g=[Garment]::new($id)
    $g.Rows($rows)
    $g.Save()
}
function Save-Top($id,$y,$hem,$width,$waist,$base,$bust=40,$mid=72){
    Save-Garment $id @(0,$y,0,100,(467-$width/2),(467+$width/2),
        $bust,446,0,100,(467-$width/2),(467+$width/2),
        $mid,570,0,100,(464-$waist/2),(464+$waist/2),
        100,$hem,0,100,(460-$base/2),(460+$base/2))
}
Save-Garment pink-dress @(0,283,0,100,100,834, 14,410,0,100,67,867, 26,524,0,100,54,870, 31,566,0,100,37,883, 35,614,0,100,63,851, 47,771,0,100,66,828, 57,908,0,100,58,854, 76,1100,0,100,82,826, 100,1390,0,100,94,834)
$g=[Garment]::new("black-blazer-white-top")
$g.Rows(@(0,248,0,100,12,799, 27,390,0,100,8,796, 43,504,0,100,62,782, 64,641,0,100,12,799, 78,704,0,100,-24,802, 100,833,0,100,-65,804))
$g.Sleeve($true,@(13,31,6,254,322,52, 28,21,8,181,391,65, 41,13,9,132,504,65, 65,29,7,226,640,55))
$g.Sleeve($false,@(13,75,5,649,330,54, 28,79,6,687,397,66, 55,84,6,694,561,63, 97,91,5,731,840,56))
$g.Save()
Save-Garment black-mini @(0,607,0,100,52,884, 21,703,0,100,74,856, 61,855,0,100,125,800,100,1030,0,100,125,800)
foreach($id in 'black-velvet','emerald-dress'){
    Save-Garment $id @(0,287,0,100,-246,1154, 13,408,0,100,-450,1330, 20,557,0,100,-470,1370, 32,746,0,100,-411,1299, 41,889,0,100,-408,1287, 60,1120,0,100,-267,1143, 83,1430,0,100,-129,1041,100,1640,0,100,0,939)
}
$silver=[Garment]::new("silver-disco")
$silver.Rows(@(0,270,0,100,-4,936, 23,417,0,100,-27,967, 41,580,24,74,258,673, 64,800,19,79,188,738, 100,1060,0,100,6,937))
$silver.Sleeve($true,@(8,29,6,265,321,55, 24,23,6,181,395,76, 43,17,6,130,505,67, 75,13,5,222,647,57))
$silver.Sleeve($false,@(8,69,6,647,321,54, 25,75,6,686,401,67, 46,79,6,696,553,58, 76,85,5,733,839,56))
$silver.Save()
Save-Garment tangerine-dress @(0,270,0,100,10,925, 21,416,0,100,-18,951, 40,575,0,100,-51,971, 49,672,0,100,0,927, 74,910,0,100,24,911, 100,1130,0,100,20,920)
Save-Garment coral-tulle-skirt @(0,605,0,100,-184,1110, 21,730,0,100,-62,988, 56,960,0,100,0,934, 100,1210,0,100,1,938)
Save-Top white-tank 291 778 730 710 760
Save-Top orange-knit-top 289 617 500 446 431 48 85
Save-Top terracotta-lace 282 733 491 477 512
$g=[Garment]::new("lolita-heart")
$g.Rows(@(0,267,0,100,-39,964, 22,419,0,100,-154,1086, 34,553,27,73,230,701, 48,702,16,84,108,810, 100,1160,0,100,5,930))
$g.Sleeve($true,@(10,33,5,257,334,62, 22,31,5,181,400,70, 34,28,5,133,505,65, 50,21,6,218,631,68))
$g.Sleeve($false,@(10,67,5,646,330,55, 22,69,5,692,408,66, 34,72,5,697,558,60, 50,79,6,729,804,64))
$g.Save()
Save-Top leopard-tee 272 804 780 784 805
Save-Garment teal-kaftan @(0,265,0,100,2,926, 27,453,0,100,-49,976, 52,813,0,100,-26,951, 100,1587,0,100,0,935)
Save-Garment velvet-slit @(0,287,0,100,173,757, 31,432,0,100,176,759, 46,570,0,100,174,752, 71,788,0,100,183,738, 100,1010,0,100,189,736)
Save-Garment olive-sundress @(0,286,0,100,-111,1074, 17,414,0,100,-168,1135, 37,576,0,100,-168,1124, 55,755,0,100,-42,984,100,1170,0,100,22,909)
Save-Garment fuchsia-gown @(0,292,0,100,-89,1014, 13,425,0,100,-132,1057, 23,567,0,100,-135,1064, 41,812,0,100,-45,972, 100,1632,0,100,0,937)
Save-Garment sand-beach @(0,277,0,100,53,880, 26,432,0,100,23,908, 48,604,0,100,27,904, 70,826,0,100,7,931,100,1090,0,100,2,934)
Save-Garment peach-robe @(0,254,0,100,70,859, 29,441,0,100,4,914, 43,573,0,100,9,904, 70,813,0,100,-16,949,100,1065,0,100,10,914)
$g=[Garment]::new('beige-knot')
$g.Rows(@(0,241,0,100,40,890, 32,409,0,100,35,896, 47,517,32,69,250,685, 100,765,34,66,326,602))
$g.Sleeve($true,@(17,26,6,263,331,51, 37,23,7,184,396,76, 63,17,11,132,505,85, 91,15,7,229,644,59))
$g.Sleeve($false,@(17,74,6,648,332,45, 37,77,7,687,396,73, 63,83,11,702,555,79, 91,85,7,735,839,56))
$g.Save()
Save-Garment denim-pleats @(0,628,0,100,70,855, 33,764,0,100,90,829,100,1040,0,100,102,821)
Save-Top sand-bows 287 662 432 450 456 47 77
Save-Top denim-cami 288 652 451 448 469 48 79
Save-Top pink-cami 287 749 459 478 510 47 74
$g=[Garment]::new('silver-shoulder')
$g.Rows(@(0,272,0,100,99,731, 29,390,0,100,90,730, 41,468,29,100,243,745, 59,576,31,100,261,726, 75,683,24,100,220,697, 89,746,20,100,200,681))
$g.Sleeve($true,@(8,24,10,261,326,50, 30,18,9,183,400,72, 58,13,9,133,503,64, 97,8,7,230,644,53))
$g.Save()
Save-Top gold-halter 252 746 475 477 436
Save-Garment backstage-bikini-bottom @(0,699,0,100,122,802, 37,784,0,100,109,823,100,922,0,100,107,824)
Save-Garment backstage-bikini-top @(0,246,0,100,245,688, 51,387,0,100,256,677, 100,539,0,100,240,694)
Save-Top backstage-pearls 332 677 657 626 627 32 67
Save-Top backstage-romance 271 815 793 815 852
Save-Top collection-heart 286 754 451 491 531
Save-Garment collection-mermaid @(0,306,0,100,-11,1004, 13,423,0,100,-88,1102, 22,568,0,100,-106,1125, 38,843,0,100,-104,1116, 62,1173,0,100,-34,1040,100,1653,0,100,1,932)
Save-Garment collection-python @(0,273,0,100,164,767, 24,429,0,100,174,755, 41,575,0,100,149,766, 69,823,0,100,183,739,100,1034,0,100,176,742)
Save-Top collection-red-tee 275 687 784 743 732 41 73
Save-Top collection-shirt 251 802 790 810 836
Save-Garment collection-shorts @(0,655,0,100,212,716, 44,796,0,100,179,746, 100,980,0,100,176,750)
$g=[Garment]::new("collection-train")
$g.Rows(@(0,267,0,100,-296,984, 16,441,0,100,-359,1012, 29,572,0,100,-350,1015, 45,832,0,100,-239,960,100,1643,0,100,0,938))
$g.Sleeve($true,@(4,47,5,258,330,56, 10,41,5,184,395,71, 16,37,5,129,505,68, 28,46,5,226,643,55))
$g.Sleeve($false,@(5,75,4,647,328,52, 11,78,4,690,410,68, 19,80,4,695,568,66, 33,84,4,732,839,65))
$g.Save()
Save-Garment collection-trousers @(0,603,0,100,182,744, 22,810,0,100,152,778, 41,999,0,100,150,776, 65,1190,0,100,131,799, 84,1391,0,100,120,810,100,1571,0,100,122,808)
Save-Top dinner-floral-lace 288 704 456 449 478
Save-Top dinner-lace-up 285 738 445 446 493
Save-Top milan-baseball-jersey 264 802 759 795 848
Save-Top milan-charcoal-tee 274 758 728 711 752
Save-Garment milan-denim-shorts @(0,620,0,100,217,712, 56,826,0,100,155,770,100,1009,0,100,151,776)
Save-Top milan-eagle-tee 267 735 808 817 808 38 81
Save-Garment milan-plaid-skirt @(0,603,0,100,155,777, 45,816,0,100,114,815,100,1017,0,100,104,823)
Save-Top milan-rhinestone-top 289 702 466 447 468 47 71
Save-Garment outerwear-crochet @(0,262,0,100,107,825, 24,423,0,100,54,879, 40,600,0,100,24,906,100,1413,0,100,21,910)
Save-Garment resort-swim @(0,282,0,100,199,734, 28,421,0,100,231,703, 49,571,0,100,229,702, 76,761,0,100,203,724,100,912,0,100,208,715)
# Sleeve boundaries at chest, cuff, and hem, measured on each card.
function Save-Jacket($id,$cut,$end,$length,$hem,$cuff,$left=0,$right=100,$start=253){
    $g=[Garment]::new($id)
    $middle=[int](32+($length-32)*.46)
    $g.Rows(@(0,$start,0,100,147,788, 14,309,0,100,122,809,
        25,380,$cut,(100-$cut),233,702, $middle,561,$end,(100-$end),255,678,
        $length,([Math]::Min(708,$hem-20)),$end,(100-$end),216,711, 100,$hem,$end,(100-$end),177,747))
    foreach($side in $true,$false){
        $direction=if($side){1}else{-1}
        $origin=if($side){0}else{100}
        $edge=if($side){$left}else{100-$right}
        $a=$origin+$direction*($cut+14)/2
        $c=$origin+$direction*($end+$edge)/2
        $s=$origin+$direction*($end+6)/2
        if($side){
            $g.Sleeve($true,@(12,$a,6,262,317,61, 30,$a,(($cut-6)/2),188,390,99, $middle,$s,(($end-4)/2),125,505,88, $cuff,$c,(($end-$edge)/2),225,639,70))
        }else{
            $g.Sleeve($false,@(12,$a,6,656,317,55, 30,$a,(($cut-6)/2),688,397,81, $middle,$s,(($end-4)/2),692,554,66, $cuff,$c,(($end-$edge)/2),733,839,56))
        }
    }
    $g.Save()
}
Save-Jacket striped-denim 23 23 92 754 100 4 96
Save-Jacket champagne-shirt 26 20 95 813 92 6 94
Save-Jacket check-tweed 24 22 85 747 100 0 100
Save-Jacket plaid-shirt 26 23 93 841 97 1 98
Save-Jacket ivory-pearls 25 24 94 848 100 2 98
Save-Jacket backstage-black-shirt 24 18 96 828 90 4 96
Save-Jacket dinner-sky-shirt 24 20 80 694 100 3 97
Save-Jacket dinner-zip-polo 22 19 91 772 100 1 99
Save-Jacket milan-cocoa-crop 24 26 69 599 100 0 100
Save-Jacket milan-pink-leopard 24 22 90 716 100 0 100 304
Save-Jacket milan-track-shirt 24 22 92 766 100 5 95
Save-Jacket outerwear-biker-jacket 24 23 91 747 100 3 96
Save-Jacket outerwear-black-hoodie 26 26 93 821 100 9 95
Save-Jacket outerwear-bomber 23 22 93 764 100 2 98
Save-Jacket outerwear-strawberry 25 23 91 787 95 5 95
Save-Jacket resort-bronze 24 18 92 767 100 0 100 240
Save-Jacket resort-olive 25 21 93 816 92 6 95
Save-Jacket resort-stripes 23 18 93 803 92 4 96
foreach($id in 'outerwear-blazer','outerwear-fur','outerwear-hoodie'){
    Save-Garment $id @(0,248,0,100,30,810, 22,359,0,100,11,811, 40,501,0,100,51,802, 54,627,0,100,51,798, 72,772,0,100,20,805,100,925,0,100,22,812)
}
Save-Garment outerwear-spa-robe @(0,236,0,100,94,834, 25,417,0,100,-13,936, 40,572,0,100,-12,941, 68,827,0,100,0,927,100,1118,0,100,1,928)
$g=[Garment]::new('cross-sleeves')
$g.Rows(@(0,255,19,81,233,699, 42,412,19,81,223,708, 62,562,19,81,246,687))
$g.Sleeve($true,@(31,10,10,229,381,74, 62,8,8,137,502,64, 86,8,7,227,647,50))
$g.Sleeve($false,@(31,90,10,683,380,64, 62,91,9,694,561,62, 86,91,8,731,840,48))
$g.Save()
$g=[Garment]::new('collection-gloves')
$g.Sleeve($true,@(0,20,20,196,407,68, 40,21,19,137,502,63, 70,24,16,232,649,48))
$g.Sleeve($false,@(0,80,20,693,421,60, 40,79,19,705,600,65, 70,76,16,731,842,47))
$g.Save()
