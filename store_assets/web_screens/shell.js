// Injects the real TailorBook mobile chrome around a screen.
// <body data-statusbar="white|scaffold" data-nav="0..3" data-fab="1">
//   data-nav: active CustomNavBar tab (0 Orders, 1 Customers, 2 Invoices, 3 Profile); omit for no nav.
//   data-fab: show the centre-docked FloatingActionButton (screens whose Scaffold has one).
(function () {
  var b = document.body;
  var screen = document.querySelector('.screen');

  var sb = document.createElement('div');
  sb.className = 'statusbar' + (b.dataset.statusbar === 'scaffold' ? ' on-scaffold' : '');
  sb.innerHTML = '<span>9:41</span><span class="sb-r">' +
    '<i class="mi" style="font-size:16px">wifi</i>' +
    '<i class="mi" style="font-size:15px">signal_cellular_alt</i>' +
    '<i class="mi" style="font-size:17px;transform:rotate(90deg)">battery_full</i></span>';
  screen.insertBefore(sb, screen.firstChild);

  if (b.dataset.nav !== undefined) {
    // Labels from app_en.arb / app_ur.arb (<html lang="ur">): navOrders, navCustomers, navInvoice, navProfile.
    var ur = document.documentElement.lang === 'ur';
    var labels = ur ? ['آرڈرز', 'گاہک', 'انوائس', 'پروفائل'] : ['Orders', 'Customers', 'Invoice', 'Profile'];
    var items = [['bag', labels[0]], ['user', labels[1]], ['billList', labels[2]], ['user', labels[3]]];
    var active = +b.dataset.nav;
    var html = '<svg class="bn-bg" width="390" height="80" viewBox="0 0 390 80"><path fill="#F7F8FC" d="M0 0H157A38 38 0 0 0 233 0H390V80H0Z"/></svg>';
    items.forEach(function (it, i) {
      if (i === 2) html += '<div class="bn-gap"></div>';
      html += '<div class="bn-item' + (i === active ? ' on' : '') + '"><span class="pill"><i class="si si-' + it[0] + '"></i></span><span class="lbl">' + it[1] + '</span></div>';
    });
    var nav = document.createElement('div');
    nav.className = 'bottomnav';
    nav.innerHTML = html;
    screen.appendChild(nav);
  }
  if (b.dataset.fab) {
    var fab = document.createElement('div');
    fab.className = 'fab';
    fab.innerHTML = '<i class="si si-addCircle"></i>';
    screen.appendChild(fab);
  }
  var g = document.createElement('div');
  g.className = 'gesture';
  screen.appendChild(g);
})();
