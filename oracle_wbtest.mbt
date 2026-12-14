///|
test "rational network 0" {
  let q = Network::new(3, [mark(0, 17.0)], [
      leg(1, 0, -9.0, s=1.0),
      leg(1, 2, -2.0, s=4.0),
      leg(0, 2, 5.0, s=2.0),
      leg(2, 1, -7.0, s=5.0),
      leg(0, 1, 0.0, s=3.0),
    ])
    .adjust()
    .precision()
  near(q.elevation(1).value, 24.8167748377434)
  near(q.covariance(1, 1), 0.8447329006490)
  near(q.covariance(1, 2), 0.2456315526710)
  near(q.elevation(2).value, 23.2587784989183)
  near(q.covariance(2, 1), 0.2456315526710)
  near(q.covariance(2, 2), 2.9083042103511)
}

///|
test "rational network 1" {
  let q = Network::new(4, [mark(0, 17.0)], [
      leg(0, 1, -6.0, s=2.0),
      leg(1, 2, 1.0, s=5.0),
      leg(3, 2, 8.0, s=3.0),
      leg(0, 3, -4.0, s=1.0),
      leg(1, 3, 3.0, s=4.0),
      leg(1, 0, -9.0, s=2.0),
    ])
    .adjust()
    .precision()
  near(q.elevation(1).value, 17.7363112391931)
  near(q.covariance(1, 1), 1.7118155619597)
  near(q.covariance(1, 2), 0.5590778097983)
  near(q.covariance(1, 3), 0.1440922190202)
  near(q.elevation(2).value, 20.6815561959654)
  near(q.covariance(2, 1), 0.5590778097983)
  near(q.covariance(2, 2), 7.2953890489914)
  near(q.covariance(2, 3), 0.7204610951009)
  near(q.elevation(3).value, 13.3818443804035)
  near(q.covariance(3, 1), 0.1440922190202)
  near(q.covariance(3, 2), 0.7204610951009)
  near(q.covariance(3, 3), 0.9279538904899)
}

///|
test "rational network 2" {
  let q = Network::new(5, [mark(0, 17.0)], [
      leg(0, 1, -3.0, s=3.0),
      leg(2, 1, 4.0, s=1.0),
      leg(2, 3, -8.0, s=4.0),
      leg(3, 4, -1.0, s=2.0),
      leg(4, 0, 6.0, s=5.0),
      leg(1, 4, -6.0, s=3.0),
      leg(0, 1, 1.0, s=1.0),
    ])
    .adjust()
    .precision()
  near(q.elevation(1).value, 17.6419254658385)
  near(q.covariance(1, 1), 0.8748447204969)
  near(q.covariance(1, 2), 0.8664596273292)
  near(q.covariance(1, 3), 0.7322981366460)
  near(q.covariance(1, 4), 0.6987577639752)
  near(q.elevation(2).value, 13.8892339544513)
  near(q.covariance(2, 1), 0.8664596273292)
  near(q.covariance(2, 2), 1.8219461697723)
  near(q.covariance(2, 3), 1.1097308488613)
  near(q.covariance(2, 4), 0.9316770186335)
  near(q.elevation(3).value, 9.8461697722567)
  near(q.covariance(3, 1), 0.7322981366460)
  near(q.covariance(3, 2), 1.1097308488613)
  near(q.covariance(3, 3), 7.1486542443064)
  near(q.covariance(3, 4), 4.6583850931677)
  near(q.elevation(4).value, 9.8354037267081)
  near(q.covariance(4, 1), 0.6987577639752)
  near(q.covariance(4, 2), 0.9316770186335)
  near(q.covariance(4, 3), 4.6583850931677)
  near(q.covariance(4, 4), 5.5900621118012)
}

///|
test "rational network 3" {
  let q = Network::new(6, [mark(0, 17.0)], [
      leg(1, 0, 0.0, s=4.0),
      leg(1, 2, 7.0, s=2.0),
      leg(2, 3, -5.0, s=5.0),
      leg(4, 3, 2.0, s=3.0),
      leg(4, 5, 9.0, s=1.0),
      leg(0, 5, -3.0, s=4.0),
      leg(5, 1, 4.0, s=2.0),
      leg(0, 1, -8.0, s=5.0),
    ])
    .adjust()
    .precision()
  near(q.elevation(1).value, 14.8451084858312)
  near(q.covariance(1, 1), 6.5168712840707)
  near(q.covariance(1, 2), 6.3933287004864)
  near(q.covariance(1, 3), 5.6211875530847)
  near(q.covariance(1, 4), 5.3432167400201)
  near(q.covariance(1, 5), 5.3123310941240)
  near(q.elevation(2).value, 20.6726893676164)
  near(q.covariance(2, 1), 6.3933287004864)
  near(q.covariance(2, 2), 9.8929812369701)
  near(q.covariance(2, 3), 6.7658095899931)
  near(q.covariance(2, 4), 5.6400277970813)
  near(q.covariance(2, 5), 5.5149409312022)
  near(q.elevation(3).value, 8.3450698787738)
  near(q.covariance(3, 1), 5.6211875530847)
  near(q.covariance(3, 2), 6.7658095899931)
  near(q.covariance(3, 3), 13.9196973206702)
  near(q.covariance(3, 4), 7.4950969037140)
  near(q.covariance(3, 5), 6.7812524129411)
  near(q.elevation(4).value, 3.7071268627905)
  near(q.covariance(4, 1), 5.3432167400201)
  near(q.covariance(4, 2), 5.6400277970813)
  near(q.covariance(4, 3), 7.4950969037140)
  near(q.covariance(4, 4), 8.1629217821018)
  near(q.covariance(4, 5), 7.2371245463671)
  near(q.elevation(5).value, 12.4140220832368)
  near(q.covariance(5, 1), 5.3123310941240)
  near(q.covariance(5, 2), 5.5149409312022)
  near(q.covariance(5, 3), 6.7812524129411)
  near(q.covariance(5, 4), 7.2371245463671)
  near(q.covariance(5, 5), 7.2877770056366)
}

///|
test "rational network 4" {
  let q = Network::new(7, [mark(0, 17.0)], [
      leg(0, 1, 3.0, s=5.0),
      leg(1, 2, -9.0, s=3.0),
      leg(3, 2, -2.0, s=1.0),
      leg(3, 4, 5.0, s=4.0),
      leg(4, 5, -7.0, s=2.0),
      leg(6, 5, 0.0, s=5.0),
      leg(0, 6, 7.0, s=3.0),
      leg(1, 6, -5.0, s=1.0),
      leg(1, 0, 2.0, s=4.0),
    ])
    .adjust()
    .precision()
  near(q.elevation(1).value, 22.9419228138308)
  near(q.covariance(1, 1), 4.9339129283523)
  near(q.covariance(1, 2), 4.8544760475739)
  near(q.covariance(1, 3), 4.8456497274874)
  near(q.covariance(1, 4), 4.7044286061034)
  near(q.covariance(1, 5), 4.6691233257574)
  near(q.covariance(1, 6), 4.4484653235950)
  near(q.elevation(2).value, 14.6834660958980)
  near(q.covariance(2, 1), 4.8544760475739)
  near(q.covariance(2, 2), 12.3273020146076)
  near(q.covariance(2, 3), 12.1576160109446)
  near(q.covariance(2, 4), 9.4426399523379)
  near(q.covariance(2, 5), 8.7638959376862)
  near(q.covariance(2, 6), 4.5217458461131)
  near(q.elevation(3).value, 16.7658597939054)
  near(q.covariance(3, 1), 4.8456497274874)
  near(q.covariance(3, 2), 12.1576160109446)
  near(q.covariance(3, 3), 12.9700567091066)
  near(q.covariance(3, 4), 9.9691078796973)
  near(q.covariance(3, 5), 9.2188706723449)
  near(q.covariance(3, 6), 4.5298881263929)
  near(q.elevation(4).value, 23.0841589620248)
  near(q.covariance(4, 1), 4.7044286061034)
  near(q.covariance(4, 2), 9.4426399523379)
  near(q.covariance(4, 3), 9.9691078796973)
  near(q.covariance(4, 4), 18.3925947174474)
  near(q.covariance(4, 5), 16.4984664268850)
  near(q.covariance(4, 6), 4.6601646108696)
  near(q.elevation(5).value, 16.4137337540546)
  near(q.covariance(5, 1), 4.6691233257574)
  near(q.covariance(5, 2), 8.7638959376862)
  near(q.covariance(5, 3), 9.2188706723449)
  near(q.covariance(5, 4), 16.4984664268850)
  near(q.covariance(5, 5), 18.3183653655200)
  near(q.covariance(5, 6), 4.6927337319888)
  near(q.elevation(6).value, 18.4735762042410)
  near(q.covariance(6, 1), 4.4484653235950)
  near(q.covariance(6, 2), 4.5217458461131)
  near(q.covariance(6, 3), 4.5298881263929)
  near(q.covariance(6, 4), 4.6601646108696)
  near(q.covariance(6, 5), 4.6927337319888)
  near(q.covariance(6, 6), 4.8962907389836)
}

///|
test "rational network 5" {
  let q = Network::new(8, [mark(0, 17.0)], [
      leg(0, 1, 6.0, s=1.0),
      leg(2, 1, -6.0, s=4.0),
      leg(2, 3, 1.0, s=2.0),
      leg(3, 4, 8.0, s=5.0),
      leg(5, 4, -4.0, s=3.0),
      leg(5, 6, 3.0, s=1.0),
      leg(6, 7, -9.0, s=4.0),
      leg(7, 0, -2.0, s=2.0),
      leg(1, 7, 5.0, s=5.0),
      leg(0, 1, -7.0, s=3.0),
    ])
    .adjust()
    .precision()
  near(q.elevation(1).value, 21.3235503696446)
  near(q.covariance(1, 1), 0.8653691992518)
  near(q.covariance(1, 2), 0.7050414180102)
  near(q.covariance(1, 3), 0.6649594726997)
  near(q.covariance(1, 4), 0.4144473145097)
  near(q.covariance(1, 5), 0.3242629375612)
  near(q.covariance(1, 6), 0.3142424512336)
  near(q.covariance(1, 7), 0.1539146699920)
  near(q.elevation(2).value, 24.2473946735548)
  near(q.covariance(2, 1), 0.7050414180102)
  near(q.covariance(2, 2), 13.1357887236127)
  near(q.covariance(2, 3), 12.2434755500134)
  near(q.covariance(2, 4), 6.6665182150174)
  near(q.covariance(2, 5), 4.6588135744188)
  near(q.covariance(2, 6), 4.4357352810190)
  near(q.covariance(2, 7), 0.8664825866215)
  near(q.elevation(3).value, 24.4783557495324)
  near(q.covariance(3, 1), 0.6649594726997)
  near(q.covariance(3, 2), 12.2434755500134)
  near(q.covariance(3, 3), 15.1381045693418)
  near(q.covariance(3, 4), 8.2295359401443)
  near(q.covariance(3, 5), 5.7424512336332)
  near(q.covariance(3, 6), 5.4661084884653)
  near(q.covariance(3, 7), 1.0446245657789)
  near(q.elevation(4).value, 27.6718624743921)
  near(q.covariance(4, 1), 0.4144473145097)
  near(q.covariance(4, 2), 6.6665182150174)
  near(q.covariance(4, 3), 8.2295359401443)
  near(q.covariance(4, 4), 17.9983967221876)
  near(q.covariance(4, 5), 12.5151866037232)
  near(q.covariance(4, 6), 11.9059410350049)
  near(q.covariance(4, 7), 2.1580119355126)
  near(q.elevation(5).value, 29.9415248953416)
  near(q.covariance(5, 1), 0.3242629375612)
  near(q.covariance(5, 2), 4.6588135744188)
  near(q.covariance(5, 3), 5.7424512336332)
  near(q.covariance(5, 4), 12.5151866037232)
  near(q.covariance(5, 5), 14.9533713369556)
  near(q.covariance(5, 6), 14.2242807517592)
  near(q.covariance(5, 7), 2.5588313886167)
  near(q.elevation(6).value, 32.7492651643360)
  near(q.covariance(6, 1), 0.3142424512336)
  near(q.covariance(6, 2), 4.4357352810190)
  near(q.covariance(6, 3), 5.4661084884653)
  near(q.covariance(6, 4), 11.9059410350049)
  near(q.covariance(6, 5), 14.2242807517592)
  near(q.covariance(6, 6), 14.4818740536207)
  near(q.covariance(6, 7), 2.6033668834061)
  near(q.elevation(7).value, 20.6731094682462)
  near(q.covariance(7, 1), 0.1539146699920)
  near(q.covariance(7, 2), 0.8664825866215)
  near(q.covariance(7, 3), 1.0446245657789)
  near(q.covariance(7, 4), 2.1580119355126)
  near(q.covariance(7, 5), 2.5588313886167)
  near(q.covariance(7, 6), 2.6033668834061)
  near(q.covariance(7, 7), 3.3159348000356)
}

///|
test "rational network 6" {
  let q = Network::new(3, [mark(0, 17.0)], [
      leg(1, 0, 9.0, s=2.0),
      leg(1, 2, -3.0, s=5.0),
      leg(0, 2, 4.0, s=3.0),
      leg(2, 1, -8.0, s=1.0),
      leg(0, 1, -1.0, s=4.0),
    ])
    .adjust()
    .precision()
  near(q.elevation(1).value, 10.5295149035652)
  near(q.covariance(1, 1), 2.4219754529515)
  near(q.covariance(1, 2), 2.1881940385739)
  near(q.elevation(2).value, 18.3857393337230)
  near(q.covariance(2, 1), 2.1881940385739)
  near(q.covariance(2, 2), 2.8457042665108)
}

///|
test "rational network 7" {
  let q = Network::new(4, [mark(0, 17.0)], [
      leg(0, 1, -7.0, s=3.0),
      leg(1, 2, 0.0, s=1.0),
      leg(3, 2, 7.0, s=4.0),
      leg(0, 3, -5.0, s=2.0),
      leg(1, 3, 2.0, s=5.0),
      leg(1, 0, 9.0, s=3.0),
    ])
    .adjust()
    .precision()
  near(q.elevation(1).value, 10.5364450127877)
  near(q.covariance(1, 1), 3.4124040920716)
  near(q.covariance(1, 2), 3.2685421994885)
  near(q.covariance(1, 3), 0.9667519181586)
  near(q.elevation(2).value, 10.9539641943734)
  near(q.covariance(2, 1), 3.2685421994885)
  near(q.covariance(2, 2), 4.0818414322251)
  near(q.covariance(2, 3), 1.0946291560102)
  near(q.elevation(3).value, 10.6342710997442)
  near(q.covariance(3, 1), 0.9667519181586)
  near(q.covariance(3, 2), 1.0946291560102)
  near(q.covariance(3, 3), 3.1406649616368)
}

///|
test "rational network 8" {
  let q = Network::new(5, [mark(0, 17.0)], [
      leg(0, 1, -4.0, s=4.0),
      leg(2, 1, 3.0, s=2.0),
      leg(2, 3, -9.0, s=5.0),
      leg(3, 4, -2.0, s=3.0),
      leg(4, 0, 5.0, s=1.0),
      leg(1, 4, -7.0, s=4.0),
      leg(0, 1, 0.0, s=2.0),
    ])
    .adjust()
    .precision()
  near(q.elevation(1).value, 17.2089123143268)
  near(q.covariance(1, 1), 2.5376137997125)
  near(q.covariance(1, 2), 2.2922855773838)
  near(q.covariance(1, 3), 0.7589841878294)
  near(q.covariance(1, 4), 0.2069956875898)
  near(q.elevation(2).value, 15.1011020603737)
  near(q.covariance(2, 1), 2.2922855773838)
  near(q.covariance(2, 2), 5.6597987541926)
  near(q.covariance(2, 3), 1.7067561092477)
  near(q.covariance(2, 4), 0.2836607570676)
  near(q.elevation(3).value, 11.6772879731672)
  near(q.covariance(3, 1), 0.7589841878294)
  near(q.covariance(3, 2), 1.7067561092477)
  near(q.covariance(3, 3), 7.6303306181121)
  near(q.covariance(3, 4), 0.7628174413033)
  near(q.elevation(4).value, 11.6847149017729)
  near(q.covariance(4, 1), 0.2069956875898)
  near(q.covariance(4, 2), 0.2836607570676)
  near(q.covariance(4, 3), 0.7628174413033)
  near(q.covariance(4, 4), 0.9353138476282)
}

///|
test "rational network 9" {
  let q = Network::new(6, [mark(0, 17.0)], [
      leg(1, 0, -1.0, s=5.0),
      leg(1, 2, 6.0, s=3.0),
      leg(2, 3, -6.0, s=1.0),
      leg(4, 3, 1.0, s=4.0),
      leg(4, 5, 8.0, s=2.0),
      leg(0, 5, -4.0, s=5.0),
      leg(5, 1, 3.0, s=3.0),
      leg(0, 1, -9.0, s=1.0),
    ])
    .adjust()
    .precision()
  near(q.elevation(1).value, 8.5398110661269)
  near(q.covariance(1, 1), 0.9334233018444)
  near(q.covariance(1, 2), 0.8726945569051)
  near(q.covariance(1, 3), 0.8659469185785)
  near(q.covariance(1, 4), 0.7579847053531)
  near(q.covariance(1, 5), 0.7309941520468)
  near(q.elevation(2).value, 12.5673414304993)
  near(q.covariance(2, 1), 0.8726945569051)
  near(q.covariance(2, 2), 7.6038686459739)
  near(q.covariance(2, 3), 7.3517768780927)
  near(q.covariance(2, 4), 3.3183085919928)
  near(q.covariance(2, 5), 2.3099415204678)
  near(q.elevation(3).value, 6.3481781376518)
  near(q.covariance(3, 1), 0.8659469185785)
  near(q.covariance(3, 2), 7.3517768780927)
  near(q.covariance(3, 3), 8.0724246513720)
  near(q.covariance(3, 4), 3.6027890238417)
  near(q.covariance(3, 5), 2.4853801169591)
  near(q.elevation(4).value, 1.8415654520918)
  near(q.covariance(4, 1), 0.7579847053531)
  near(q.covariance(4, 2), 3.3183085919928)
  near(q.covariance(4, 3), 3.6027890238417)
  near(q.covariance(4, 4), 8.1544759334233)
  near(q.covariance(4, 5), 5.2923976608187)
  near(q.elevation(5).value, 8.9649122807018)
  near(q.covariance(5, 1), 0.7309941520468)
  near(q.covariance(5, 2), 2.3099415204678)
  near(q.covariance(5, 3), 2.4853801169591)
  near(q.covariance(5, 4), 5.2923976608187)
  near(q.covariance(5, 5), 5.9941520467836)
}

///|
test "rational network 10" {
  let q = Network::new(7, [mark(0, 17.0)], [
      leg(0, 1, 2.0, s=1.0),
      leg(1, 2, 9.0, s=4.0),
      leg(3, 2, -3.0, s=2.0),
      leg(3, 4, 4.0, s=5.0),
      leg(4, 5, -8.0, s=3.0),
      leg(6, 5, -1.0, s=1.0),
      leg(0, 6, 6.0, s=4.0),
      leg(1, 6, -6.0, s=2.0),
      leg(1, 0, 1.0, s=5.0),
    ])
    .adjust()
    .precision()
  near(q.elevation(1).value, 19.3074450990894)
  near(q.covariance(1, 1), 0.9168530829579)
  near(q.covariance(1, 2), 0.8664419168846)
  near(q.covariance(1, 3), 0.8538391253663)
  near(q.covariance(1, 4), 0.7750716783768)
  near(q.covariance(1, 5), 0.7467153974605)
  near(q.covariance(1, 6), 0.7435646995810)
  near(q.elevation(2).value, 24.7166577396893)
  near(q.covariance(2, 1), 0.8664419168846)
  near(q.covariance(2, 2), 12.4201770692208)
  near(q.covariance(2, 3), 11.3086108573049)
  near(q.covariance(2, 4), 4.3613220328303)
  near(q.covariance(2, 5), 1.8602980560194)
  near(q.covariance(2, 6), 1.5824065030404)
  near(q.elevation(3).value, 26.8189608998393)
  near(q.covariance(3, 1), 0.8538391253663)
  near(q.covariance(3, 2), 11.3086108573049)
  near(q.covariance(3, 3), 13.9223037902895)
  near(q.covariance(3, 4), 5.2578846214437)
  near(q.covariance(3, 5), 2.1386937206591)
  near(q.covariance(3, 6), 1.7921169539053)
  near(q.elevation(4).value, 25.2083556507766)
  near(q.covariance(4, 1), 0.7750716783768)
  near(q.covariance(4, 2), 4.3613220328303)
  near(q.covariance(4, 3), 5.2578846214437)
  near(q.covariance(4, 4), 10.8614008002773)
  near(q.covariance(4, 5), 3.8786666246574)
  near(q.covariance(4, 6), 3.1028072718107)
  near(q.elevation(5).value, 15.1885377611141)
  near(q.covariance(5, 1), 0.7467153974605)
  near(q.covariance(5, 2), 1.8602980560194)
  near(q.covariance(5, 3), 2.1386937206591)
  near(q.covariance(5, 4), 3.8786666246574)
  near(q.covariance(5, 5), 4.5050568700967)
  near(q.covariance(5, 6), 3.5746557862567)
  near(q.elevation(6).value, 15.9641135511516)
  near(q.covariance(6, 1), 0.7435646995810)
  near(q.covariance(6, 2), 1.5824065030404)
  near(q.covariance(6, 3), 1.7921169539053)
  near(q.covariance(6, 4), 3.1028072718107)
  near(q.covariance(6, 5), 3.5746557862567)
  near(q.covariance(6, 6), 3.6270833989729)
}

///|
test "rational network 11" {
  let q = Network::new(8, [mark(0, 17.0)], [
      leg(0, 1, 5.0, s=2.0),
      leg(2, 1, -7.0, s=5.0),
      leg(2, 3, 0.0, s=3.0),
      leg(3, 4, 7.0, s=1.0),
      leg(5, 4, -5.0, s=4.0),
      leg(5, 6, 2.0, s=2.0),
      leg(6, 7, 9.0, s=5.0),
      leg(7, 0, -3.0, s=3.0),
      leg(1, 7, 4.0, s=1.0),
      leg(0, 1, -8.0, s=4.0),
    ])
    .adjust()
    .precision()
  near(q.elevation(1).value, 18.4970979217375)
  near(q.covariance(1, 1), 2.4235161954690)
  near(q.covariance(1, 2), 2.3486238532110)
  near(q.covariance(1, 3), 2.3216626099981)
  near(q.covariance(1, 4), 2.3186669163078)
  near(q.covariance(1, 5), 2.2707358172627)
  near(q.covariance(1, 6), 2.2587530425014)
  near(q.covariance(1, 7), 2.1838607002434)
  near(q.elevation(2).value, 17.3853211009174)
  near(q.covariance(2, 1), 2.3486238532110)
  near(q.covariance(2, 2), 19.5504587155963)
  near(q.covariance(2, 3), 16.7431192660550)
  near(q.covariance(2, 4), 16.4311926605505)
  near(q.covariance(2, 5), 11.4403669724771)
  near(q.covariance(2, 6), 10.1926605504587)
  near(q.covariance(2, 7), 2.3944954128440)
  near(q.elevation(3).value, 14.4650814454222)
  near(q.covariance(3, 1), 2.3216626099981)
  near(q.covariance(3, 2), 16.7431192660550)
  near(q.covariance(3, 3), 21.9348436622355)
  near(q.covariance(3, 4), 21.5117019284778)
  near(q.covariance(3, 5), 14.7414341883542)
  near(q.covariance(3, 6), 13.0488672533233)
  near(q.covariance(3, 7), 2.4703239093803)
  near(q.elevation(4).value, 21.1406103725894)
  near(q.covariance(4, 1), 2.3186669163078)
  near(q.covariance(4, 2), 16.4311926605505)
  near(q.covariance(4, 3), 21.5117019284778)
  near(q.covariance(4, 4), 22.0762029582475)
  near(q.covariance(4, 5), 15.1082194345628)
  near(q.covariance(4, 6), 13.3662235536416)
  near(q.covariance(4, 7), 2.4787492978843)
  near(q.elevation(5).value, 20.9490732072646)
  near(q.covariance(5, 1), 2.2707358172627)
  near(q.covariance(5, 2), 11.4403669724771)
  near(q.covariance(5, 3), 14.7414341883542)
  near(q.covariance(5, 4), 15.1082194345628)
  near(q.covariance(5, 5), 20.9767833739000)
  near(q.covariance(5, 6), 18.4439243587343)
  near(q.covariance(5, 7), 2.6135555139487)
  near(q.elevation(6).value, 21.6511889159333)
  near(q.covariance(6, 1), 2.2587530425014)
  near(q.covariance(6, 2), 10.1926605504587)
  near(q.covariance(6, 3), 13.0488672533233)
  near(q.covariance(6, 4), 13.3662235536416)
  near(q.covariance(6, 5), 18.4439243587343)
  near(q.covariance(6, 6), 19.7133495600075)
  near(q.covariance(6, 7), 2.6472570679648)
  near(q.elevation(7).value, 22.5394120951133)
  near(q.covariance(7, 1), 2.1838607002434)
  near(q.covariance(7, 2), 2.3944954128440)
  near(q.covariance(7, 3), 2.4703239093803)
  near(q.covariance(7, 4), 2.4787492978843)
  near(q.covariance(7, 5), 2.6135555139487)
  near(q.covariance(7, 6), 2.6472570679648)
  near(q.covariance(7, 7), 2.8578917805654)
}

///|
test "rational network 12" {
  let q = Network::new(3, [mark(0, 17.0)], [
      leg(1, 0, 8.0, s=3.0),
      leg(1, 2, -4.0, s=1.0),
      leg(0, 2, 3.0, s=4.0),
      leg(2, 1, -9.0, s=2.0),
      leg(0, 1, -2.0, s=5.0),
    ])
    .adjust()
    .precision()
  near(q.elevation(1).value, 13.6435568952524)
  near(q.covariance(1, 1), 4.7475508666164)
  near(q.covariance(1, 2), 4.5214770158252)
  near(q.elevation(2).value, 12.6129113288119)
  near(q.covariance(2, 1), 4.5214770158252)
  near(q.covariance(2, 2), 5.0680733484049)
}

///|
test "rational network 13" {
  let q = Network::new(4, [mark(0, 17.0)], [
      leg(0, 1, -8.0, s=4.0),
      leg(1, 2, -1.0, s=2.0),
      leg(3, 2, 6.0, s=5.0),
      leg(0, 3, -6.0, s=3.0),
      leg(1, 3, 1.0, s=1.0),
      leg(1, 0, 8.0, s=4.0),
    ])
    .adjust()
    .precision()
  near(q.elevation(1).value, 9.5640074211503)
  near(q.covariance(1, 1), 4.4378478664193)
  near(q.covariance(1, 2), 4.3784786641929)
  near(q.covariance(1, 3), 4.0074211502783)
  near(q.elevation(2).value, 9.6400742115028)
  near(q.covariance(2, 1), 4.3784786641929)
  near(q.covariance(2, 2), 7.7847866419295)
  near(q.covariance(2, 3), 4.0742115027829)
  near(q.elevation(3).value, 10.3654916512059)
  near(q.covariance(3, 1), 4.0074211502783)
  near(q.covariance(3, 2), 4.0742115027829)
  near(q.covariance(3, 3), 4.4916512059369)
}

///|
test "rational network 14" {
  let q = Network::new(5, [mark(0, 17.0)], [
      leg(0, 1, -5.0, s=5.0),
      leg(2, 1, 2.0, s=3.0),
      leg(2, 3, 9.0, s=1.0),
      leg(3, 4, -3.0, s=4.0),
      leg(4, 0, 4.0, s=2.0),
      leg(1, 4, -8.0, s=5.0),
      leg(0, 1, -1.0, s=3.0),
    ])
    .adjust()
    .precision()
  near(q.elevation(1).value, 14.9911628940288)
  near(q.covariance(1, 1), 4.7431561798030)
  near(q.covariance(1, 2), 3.4934955937893)
  near(q.covariance(1, 3), 3.3546444175656)
  near(q.covariance(1, 4), 1.1330255979857)
  near(q.elevation(2).value, 10.9068401174990)
  near(q.covariance(2, 1), 3.4934955937893)
  near(q.covariance(2, 2), 8.8224926563156)
  near(q.covariance(2, 3), 8.4146034410407)
  near(q.covariance(2, 4), 1.8883759966429)
  near(q.elevation(3).value, 19.6752486978845)
  near(q.covariance(3, 1), 3.3546444175656)
  near(q.covariance(3, 2), 8.4146034410407)
  near(q.covariance(3, 3), 8.9768211103157)
  near(q.covariance(3, 4), 1.9723038187159)
  near(q.elevation(4).value, 12.9697859840537)
  near(q.covariance(4, 1), 1.1330255979857)
  near(q.covariance(4, 2), 1.8883759966429)
  near(q.covariance(4, 3), 1.9723038187159)
  near(q.covariance(4, 4), 3.3151489718842)
}

///|
test "rational network 15" {
  let q = Network::new(6, [mark(0, 17.0)], [
      leg(1, 0, -2.0, s=1.0),
      leg(1, 2, 5.0, s=4.0),
      leg(2, 3, -7.0, s=2.0),
      leg(4, 3, 0.0, s=5.0),
      leg(4, 5, 7.0, s=3.0),
      leg(0, 5, -5.0, s=1.0),
      leg(5, 1, 2.0, s=4.0),
      leg(0, 1, 9.0, s=2.0),
    ])
    .adjust()
    .precision()
  near(q.elevation(1).value, 19.9474747474747)
  near(q.covariance(1, 1), 0.7547474747475)
  near(q.covariance(1, 2), 0.5478787878788)
  near(q.covariance(1, 3), 0.4961616161616)
  near(q.covariance(1, 4), 0.1729292929293)
  near(q.covariance(1, 5), 0.0565656565657)
  near(q.elevation(2).value, 21.2787878787879)
  near(q.covariance(2, 1), 0.5478787878788)
  near(q.covariance(2, 2), 11.7381818181818)
  near(q.covariance(2, 3), 10.5357575757576)
  near(q.covariance(2, 4), 3.0206060606061)
  near(q.covariance(2, 5), 0.3151515151515)
  near(q.elevation(3).value, 13.3616161616162)
  near(q.covariance(3, 1), 0.4961616161616)
  near(q.covariance(3, 2), 10.5357575757576)
  near(q.covariance(3, 3), 13.0456565656566)
  near(q.covariance(3, 4), 3.7325252525253)
  near(q.covariance(3, 5), 0.3797979797980)
  near(q.elevation(4).value, 7.6292929292929)
  near(q.covariance(4, 1), 0.1729292929293)
  near(q.covariance(4, 2), 3.0206060606061)
  near(q.covariance(4, 3), 3.7325252525253)
  near(q.covariance(4, 4), 8.1820202020202)
  near(q.covariance(4, 5), 0.7838383838384)
  near(q.elevation(5).value, 12.5656565656566)
  near(q.covariance(5, 1), 0.0565656565657)
  near(q.covariance(5, 2), 0.3151515151515)
  near(q.covariance(5, 3), 0.3797979797980)
  near(q.covariance(5, 4), 0.7838383838384)
  near(q.covariance(5, 5), 0.9292929292929)
}

///|
test "rational network 16" {
  let q = Network::new(7, [mark(0, 17.0)], [
      leg(0, 1, 1.0, s=2.0),
      leg(1, 2, 8.0, s=5.0),
      leg(3, 2, -4.0, s=3.0),
      leg(3, 4, 3.0, s=1.0),
      leg(4, 5, -9.0, s=4.0),
      leg(6, 5, -2.0, s=2.0),
      leg(0, 6, 5.0, s=5.0),
      leg(1, 6, -7.0, s=3.0),
      leg(1, 0, 0.0, s=1.0),
    ])
    .adjust()
    .precision()
  near(q.elevation(1).value, 17.4311806914547)
  near(q.covariance(1, 1), 0.7809151057683)
  near(q.covariance(1, 2), 0.6970459416643)
  near(q.covariance(1, 3), 0.6668530425869)
  near(q.covariance(1, 4), 0.6634982760227)
  near(q.covariance(1, 5), 0.6098220109962)
  near(q.covariance(1, 6), 0.5964029447395)
  near(q.elevation(2).value, 20.5877364644488)
  near(q.covariance(2, 1), 0.6970459416643)
  near(q.covariance(2, 2), 15.4789861149939)
  near(q.covariance(2, 3), 11.8004845773926)
  near(q.covariance(2, 4), 11.3917621843258)
  near(q.covariance(2, 5), 4.8522038952567)
  near(q.covariance(2, 6), 3.2173143229895)
  near(q.elevation(3).value, 22.8440965427267)
  near(q.covariance(3, 1), 0.6668530425869)
  near(q.covariance(3, 2), 11.8004845773926)
  near(q.covariance(3, 3), 15.8085919299227)
  near(q.covariance(3, 4), 15.2539371913149)
  near(q.covariance(3, 5), 6.3794613735905)
  near(q.covariance(3, 6), 4.1608424191594)
  near(q.elevation(4).value, 25.6503587736464)
  near(q.covariance(4, 1), 0.6634982760227)
  near(q.covariance(4, 2), 11.3917621843258)
  near(q.covariance(4, 3), 15.2539371913149)
  near(q.covariance(4, 4), 15.6830677476470)
  near(q.covariance(4, 5), 6.5491566489610)
  near(q.covariance(4, 6), 4.2656788742894)
  near(q.elevation(5).value, 13.5505544683627)
  near(q.covariance(5, 1), 0.6098220109962)
  near(q.covariance(5, 2), 4.8522038952567)
  near(q.covariance(5, 3), 6.3794613735905)
  near(q.covariance(5, 4), 6.5491566489610)
  near(q.covariance(5, 5), 9.2642810548877)
  near(q.covariance(5, 6), 5.9430621563694)
  near(q.elevation(6).value, 14.7756033920417)
  near(q.covariance(6, 1), 0.5964029447395)
  near(q.covariance(6, 2), 3.2173143229895)
  near(q.covariance(6, 3), 4.1608424191594)
  near(q.covariance(6, 4), 4.2656788742894)
  near(q.covariance(6, 5), 5.9430621563694)
  near(q.covariance(6, 6), 6.3624079768894)
}

///|
test "rational network 17" {
  let q = Network::new(8, [mark(0, 17.0)], [
      leg(0, 1, 4.0, s=3.0),
      leg(2, 1, -8.0, s=1.0),
      leg(2, 3, -1.0, s=4.0),
      leg(3, 4, 6.0, s=2.0),
      leg(5, 4, -6.0, s=5.0),
      leg(5, 6, 1.0, s=3.0),
      leg(6, 7, 8.0, s=1.0),
      leg(7, 0, -4.0, s=4.0),
      leg(1, 7, 3.0, s=2.0),
      leg(0, 1, -9.0, s=5.0),
    ])
    .adjust()
    .precision()
  near(q.elevation(1).value, 17.2510603467520)
  near(q.covariance(1, 1), 4.9557258724607)
  near(q.covariance(1, 2), 4.9389835553241)
  near(q.covariance(1, 3), 4.6711064811370)
  near(q.covariance(1, 4), 4.6041372125902)
  near(q.covariance(1, 5), 4.1855792841729)
  near(q.covariance(1, 6), 4.0348984299427)
  near(q.covariance(1, 7), 4.0181561128060)
  near(q.elevation(2).value, 24.8312932509859)
  near(q.covariance(2, 1), 4.9389835553241)
  near(q.covariance(2, 2), 5.9054059081777)
  near(q.covariance(2, 3), 5.3681635538359)
  near(q.covariance(2, 4), 5.2338529652504)
  near(q.covariance(2, 5), 4.3944117865913)
  near(q.covariance(2, 6), 4.0922129622740)
  near(q.covariance(2, 7), 4.0586353151276)
  near(q.elevation(3).value, 17.1150197187291)
  near(q.covariance(3, 1), 4.6711064811370)
  near(q.covariance(3, 2), 5.3681635538359)
  near(q.covariance(3, 3), 16.5210767170176)
  near(q.covariance(3, 4), 15.3093050078131)
  near(q.covariance(3, 5), 7.7357318252846)
  near(q.covariance(3, 6), 5.0092454795744)
  near(q.covariance(3, 7), 4.7063025522732)
  near(q.elevation(4).value, 21.4359513356649)
  near(q.covariance(4, 1), 4.6041372125902)
  near(q.covariance(4, 2), 5.2338529652504)
  near(q.covariance(4, 3), 15.3093050078131)
  near(q.covariance(4, 4), 17.8281680184538)
  near(q.covariance(4, 5), 8.5710618349580)
  near(q.covariance(4, 6), 5.2385036088995)
  near(q.covariance(4, 7), 4.8682193615596)
  near(q.elevation(5).value, 16.9417739415135)
  near(q.covariance(5, 1), 4.1855792841729)
  near(q.covariance(5, 2), 4.3944117865913)
  near(q.covariance(5, 3), 7.7357318252846)
  near(q.covariance(5, 4), 8.5710618349580)
  near(q.covariance(5, 5), 13.7918743954163)
  near(q.covariance(5, 6), 6.6713669171813)
  near(q.covariance(5, 7), 5.8801994195997)
  near(q.elevation(6).value, 14.1638700796190)
  near(q.covariance(6, 1), 4.0348984299427)
  near(q.covariance(6, 2), 4.0922129622740)
  near(q.covariance(6, 3), 5.0092454795744)
  near(q.covariance(6, 4), 5.2385036088995)
  near(q.covariance(6, 5), 6.6713669171813)
  near(q.covariance(6, 6), 7.1871977081628)
  near(q.covariance(6, 7), 6.2445122404941)
  near(q.elevation(7).value, 21.7441029838530)
  near(q.covariance(7, 1), 4.0181561128060)
  near(q.covariance(7, 2), 4.0586353151276)
  near(q.covariance(7, 3), 4.7063025522732)
  near(q.covariance(7, 4), 4.8682193615596)
  near(q.covariance(7, 5), 5.8801994195997)
  near(q.covariance(7, 6), 6.2445122404941)
  near(q.covariance(7, 7), 6.2849914428157)
}

///|
test "rational network 18" {
  let q = Network::new(3, [mark(0, 17.0)], [
      leg(1, 0, 7.0, s=4.0),
      leg(1, 2, -5.0, s=2.0),
      leg(0, 2, 2.0, s=5.0),
      leg(2, 1, 9.0, s=3.0),
      leg(0, 1, -3.0, s=1.0),
    ])
    .adjust()
    .precision()
  near(q.elevation(1).value, 14.1405831363278)
  near(q.covariance(1, 1), 0.9103230890465)
  near(q.covariance(1, 2), 0.8195429472025)
  near(q.elevation(2).value, 9.0157604412924)
  near(q.covariance(2, 1), 0.8195429472025)
  near(q.covariance(2, 2), 3.2308904649330)
}

///|
test "rational network 19" {
  let q = Network::new(4, [mark(0, 17.0)], [
      leg(0, 1, -9.0, s=5.0),
      leg(1, 2, -2.0, s=3.0),
      leg(3, 2, 5.0, s=1.0),
      leg(0, 3, -7.0, s=4.0),
      leg(1, 3, 0.0, s=2.0),
      leg(1, 0, 7.0, s=5.0),
    ])
    .adjust()
    .precision()
  near(q.elevation(1).value, 10.1958997722096)
  near(q.covariance(1, 1), 7.5170842824601)
  near(q.covariance(1, 2), 6.4920273348519)
  near(q.covariance(1, 3), 6.3781321184510)
  near(q.elevation(2).value, 12.9419134396355)
  near(q.covariance(2, 1), 6.4920273348519)
  near(q.covariance(2, 2), 8.4703872437358)
  near(q.covariance(2, 3), 7.6902050113895)
  near(q.elevation(3).value, 8.4692482915718)
  near(q.covariance(3, 1), 6.3781321184510)
  near(q.covariance(3, 2), 7.6902050113895)
  near(q.covariance(3, 3), 7.8359908883827)
}

///|
test "rational network 20" {
  let q = Network::new(5, [mark(0, 17.0)], [
      leg(0, 1, -6.0, s=1.0),
      leg(2, 1, 1.0, s=4.0),
      leg(2, 3, 8.0, s=2.0),
      leg(3, 4, -4.0, s=5.0),
      leg(4, 0, 3.0, s=3.0),
      leg(1, 4, -9.0, s=1.0),
      leg(0, 1, -2.0, s=4.0),
    ])
    .adjust()
    .precision()
  near(q.elevation(1).value, 12.2268415505328)
  near(q.covariance(1, 1), 0.8600538704766)
  near(q.covariance(1, 2), 0.8300737791310)
  near(q.covariance(1, 3), 0.8225787562946)
  near(q.covariance(1, 4), 0.7757348635672)
  near(q.elevation(2).value, 7.4193699496428)
  near(q.covariance(2, 1), 0.8300737791310)
  near(q.covariance(2, 2), 11.2237966975056)
  near(q.covariance(2, 3), 9.8222274270992)
  near(q.covariance(2, 4), 1.0624194870594)
  near(q.elevation(3).value, 14.4675020494203)
  near(q.covariance(3, 1), 0.8225787562946)
  near(q.covariance(3, 2), 9.8222274270992)
  near(q.covariance(3, 3), 12.0721395948003)
  near(q.covariance(3, 4), 1.1340906429324)
  near(q.elevation(4).value, 4.5183276730296)
  near(q.covariance(4, 1), 0.7757348635672)
  near(q.covariance(4, 2), 1.0624194870594)
  near(q.covariance(4, 3), 1.1340906429324)
  near(q.covariance(4, 4), 1.5820353671390)
}

///|
test "rational network 21" {
  let q = Network::new(6, [mark(0, 17.0)], [
      leg(1, 0, -3.0, s=2.0),
      leg(1, 2, 4.0, s=5.0),
      leg(2, 3, -8.0, s=3.0),
      leg(4, 3, -1.0, s=1.0),
      leg(4, 5, 6.0, s=4.0),
      leg(0, 5, -6.0, s=2.0),
      leg(5, 1, 1.0, s=5.0),
      leg(0, 1, 8.0, s=3.0),
    ])
    .adjust()
    .precision()
  near(q.elevation(1).value, 20.2618750806001)
  near(q.covariance(1, 1), 2.4435369470834)
  near(q.covariance(1, 2), 1.4763358122340)
  near(q.covariance(1, 3), 1.1281434036883)
  near(q.covariance(1, 4), 1.0894553582943)
  near(q.covariance(1, 5), 0.4704466319907)
  near(q.elevation(2).value, 19.1550530885956)
  near(q.covariance(2, 1), 1.4763358122340)
  near(q.covariance(2, 2), 14.4131883248076)
  near(q.covariance(2, 3), 10.0704552293341)
  near(q.covariance(2, 4), 9.5879293298371)
  near(q.covariance(2, 5), 1.8675149378842)
  near(q.elevation(3).value, 9.3165971714740)
  near(q.covariance(3, 1), 1.1281434036883)
  near(q.covariance(3, 2), 10.0704552293341)
  near(q.covariance(3, 3), 13.2896874865667)
  near(q.covariance(3, 4), 12.6473799595925)
  near(q.covariance(3, 5), 2.3704595280058)
  near(q.elevation(4).value, 10.1123242917938)
  near(q.covariance(4, 1), 1.0894553582943)
  near(q.covariance(4, 2), 9.5879293298371)
  near(q.covariance(4, 3), 12.6473799595925)
  near(q.covariance(4, 4), 12.9873189184542)
  near(q.covariance(4, 5), 2.4263422602416)
  near(q.elevation(5).value, 12.8439582169110)
  near(q.covariance(5, 1), 0.4704466319907)
  near(q.covariance(5, 2), 1.8675149378842)
  near(q.covariance(5, 3), 2.3704595280058)
  near(q.covariance(5, 4), 2.4263422602416)
  near(q.covariance(5, 5), 3.3204659760134)
}

///|
test "rational network 22" {
  let q = Network::new(7, [mark(0, 17.0)], [
      leg(0, 1, 0.0, s=3.0),
      leg(1, 2, 7.0, s=1.0),
      leg(3, 2, -5.0, s=4.0),
      leg(3, 4, 2.0, s=2.0),
      leg(4, 5, 9.0, s=5.0),
      leg(6, 5, -3.0, s=3.0),
      leg(0, 6, 4.0, s=1.0),
      leg(1, 6, -8.0, s=4.0),
      leg(1, 0, -1.0, s=2.0),
    ])
    .adjust()
    .precision()
  near(q.elevation(1).value, 18.3169113211341)
  near(q.covariance(1, 1), 2.2947918761311)
  near(q.covariance(1, 2), 2.2561833903077)
  near(q.covariance(1, 3), 1.6384476171325)
  near(q.covariance(1, 4), 1.4840136738387)
  near(q.covariance(1, 5), 0.5188015282526)
  near(q.covariance(1, 6), 0.1713251558415)
  near(q.elevation(2).value, 24.8888665460151)
  near(q.covariance(2, 1), 2.2561833903077)
  near(q.covariance(2, 2), 3.2003485488304)
  near(q.covariance(2, 3), 2.3069910851934)
  near(q.covariance(2, 4), 2.0836517192841)
  near(q.covariance(2, 5), 0.6877806823514)
  near(q.covariance(2, 6), 0.1852671090556)
  near(q.elevation(3).value, 23.0401501441115)
  near(q.covariance(3, 1), 1.6384476171325)
  near(q.covariance(3, 2), 2.3069910851934)
  near(q.covariance(3, 3), 13.0036865741672)
  near(q.covariance(3, 4), 11.6778604464106)
  near(q.covariance(3, 5), 3.3914471479322)
  near(q.covariance(3, 6), 0.4083383604799)
  near(q.elevation(4).value, 23.3279710436356)
  near(q.covariance(4, 1), 1.4840136738387)
  near(q.covariance(4, 2), 2.0836517192841)
  near(q.covariance(4, 3), 11.6778604464106)
  near(q.covariance(4, 4), 14.0764126281922)
  near(q.covariance(4, 5), 4.0673637643274)
  near(q.covariance(4, 6), 0.4641061733360)
  near(q.elevation(5).value, 21.6268516656612)
  near(q.covariance(5, 1), 0.5188015282526)
  near(q.covariance(5, 2), 0.6877806823514)
  near(q.covariance(5, 3), 3.3914471479322)
  near(q.covariance(5, 4), 4.0673637643274)
  near(q.covariance(5, 5), 8.2918426167974)
  near(q.covariance(5, 6), 0.8126550036866)
  near(q.elevation(6).value, 20.7744486895905)
  near(q.covariance(6, 1), 0.1713251558415)
  near(q.covariance(6, 2), 0.1852671090556)
  near(q.covariance(6, 3), 0.4083383604799)
  near(q.covariance(6, 4), 0.4641061733360)
  near(q.covariance(6, 5), 0.8126550036866)
  near(q.covariance(6, 6), 0.9381325826128)
}

///|
test "rational network 23" {
  let q = Network::new(8, [mark(0, 17.0)], [
      leg(0, 1, 3.0, s=4.0),
      leg(2, 1, -9.0, s=2.0),
      leg(2, 3, -2.0, s=5.0),
      leg(3, 4, 5.0, s=3.0),
      leg(5, 4, -7.0, s=1.0),
      leg(5, 6, 0.0, s=4.0),
      leg(6, 7, 7.0, s=2.0),
      leg(7, 0, -5.0, s=5.0),
      leg(1, 7, 2.0, s=3.0),
      leg(0, 1, 9.0, s=1.0),
    ])
    .adjust()
    .precision()
  near(q.elevation(1).value, 25.4009996155325)
  near(q.covariance(1, 1), 0.9149301550686)
  near(q.covariance(1, 2), 0.9001666025887)
  near(q.covariance(1, 3), 0.8078943995899)
  near(q.covariance(1, 4), 0.7746764065103)
  near(q.covariance(1, 5), 0.7709855183904)
  near(q.covariance(1, 6), 0.7119313084711)
  near(q.covariance(1, 7), 0.6971677559913)
  near(q.elevation(2).value, 32.8508266051519)
  near(q.covariance(2, 1), 0.9001666025887)
  near(q.covariance(2, 2), 4.6418044341920)
  near(q.covariance(2, 3), 3.0270408817122)
  near(q.covariance(2, 4), 2.4457260028194)
  near(q.covariance(2, 5), 2.3811354607202)
  near(q.covariance(2, 6), 1.3476867871332)
  near(q.covariance(2, 7), 1.0893246187364)
  near(q.elevation(3).value, 21.1622452902730)
  near(q.covariance(3, 1), 0.8078943995899)
  near(q.covariance(3, 2), 3.0270408817122)
  near(q.covariance(3, 3), 16.8967063949763)
  near(q.covariance(3, 4), 12.8897859797514)
  near(q.covariance(3, 5), 12.4445726002819)
  near(q.covariance(3, 6), 5.3211585287710)
  near(q.covariance(3, 7), 3.5403050108932)
  near(q.elevation(4).value, 22.6743560169166)
  near(q.covariance(4, 1), 0.7746764065103)
  near(q.covariance(4, 2), 2.4457260028194)
  near(q.covariance(4, 3), 12.8897859797514)
  near(q.covariance(4, 4), 16.6496475714469)
  near(q.covariance(4, 5), 16.0674099705242)
  near(q.covariance(4, 6), 6.7516083557606)
  near(q.covariance(4, 7), 4.4226579520697)
  near(q.elevation(5).value, 29.2868127643214)
  near(q.covariance(5, 1), 0.7709855183904)
  near(q.covariance(5, 2), 2.3811354607202)
  near(q.covariance(5, 3), 12.4445726002819)
  near(q.covariance(5, 4), 16.0674099705242)
  near(q.covariance(5, 5), 16.4699474561066)
  near(q.covariance(5, 6), 6.9105472254261)
  near(q.covariance(5, 7), 4.5206971677560)
  near(q.elevation(6).value, 23.0861207227989)
  near(q.covariance(6, 1), 0.7119313084711)
  near(q.covariance(6, 2), 1.3476867871332)
  near(q.covariance(6, 3), 5.3211585287710)
  near(q.covariance(6, 4), 6.7516083557606)
  near(q.covariance(6, 5), 6.9105472254261)
  near(q.covariance(6, 6), 9.4535691400743)
  near(q.covariance(6, 7), 6.0893246187364)
  near(q.elevation(7).value, 28.5359477124183)
  near(q.covariance(7, 1), 0.6971677559913)
  near(q.covariance(7, 2), 1.0893246187364)
  near(q.covariance(7, 3), 3.5403050108932)
  near(q.covariance(7, 4), 4.4226579520697)
  near(q.covariance(7, 5), 4.5206971677560)
  near(q.covariance(7, 6), 6.0893246187364)
  near(q.covariance(7, 7), 6.4814814814815)
}
