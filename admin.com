<!DOCTYPE html>
<html lang="id">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0" />
  <title>Admin — Ayam Jaya Mandiri</title>
  <script src="https://cdn.tailwindcss.com"></script>
  <style>
    @import url('https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700;800&display=swap');
    * { font-family: 'Plus Jakarta Sans', sans-serif; box-sizing: border-box; }
    body { background: #eef2ea; margin: 0; color: #111827; }
    .no-scrollbar::-webkit-scrollbar { display: none; }
    .no-scrollbar { -ms-overflow-style: none; scrollbar-width: none; }
  </style>
</head>
<body class="min-h-screen flex justify-center items-stretch md:py-6 md:px-4">
  <div id="app" class="w-full max-w-[480px] md:max-w-5xl min-h-screen md:min-h-[780px] bg-white md:rounded-[32px] md:shadow-2xl md:border md:border-gray-200 overflow-hidden flex flex-col">

    <!-- Toast -->
    <div id="toast" class="fixed top-5 left-1/2 -translate-x-1/2 z-50 bg-[#254911] text-white text-xs font-bold px-4 py-2.5 rounded-full shadow-xl opacity-0 pointer-events-none transition-all duration-300">
      <span id="toast-text">Berhasil</span>
    </div>

    <!-- Header -->
    <header class="bg-[#254911] text-white px-5 py-4 flex items-center justify-between gap-3">
      <div>
        <div class="text-[10px] font-extrabold uppercase tracking-wider text-[#cfe3bf]">Panel Admin</div>
        <h1 class="text-lg md:text-xl font-extrabold leading-tight">Ayam Jaya Mandiri</h1>
      </div>
      <div class="flex items-center gap-2">
        <a href="./index.html" class="px-3 py-1.5 rounded-xl bg-white/15 hover:bg-white/25 text-[11px] font-extrabold">Katalog</a>
        <button type="button" onclick="exportData()" class="px-3 py-1.5 rounded-xl bg-white/15 hover:bg-white/25 text-[11px] font-extrabold">Export</button>
        <label class="px-3 py-1.5 rounded-xl bg-[#ff8c00] hover:bg-[#e67e00] text-[11px] font-extrabold cursor-pointer">
          Import
          <input type="file" accept="application/json" onchange="importData(event)" class="hidden" />
        </label>
      </div>
    </header>

    <!-- Konten -->
    <main id="content" class="flex-1 overflow-y-auto no-scrollbar p-4 md:p-6 pb-24 space-y-5"></main>

    <!-- Navigasi Bawah -->
    <nav class="fixed bottom-0 left-1/2 -translate-x-1/2 w-full max-w-[480px] md:max-w-5xl bg-white border-t border-gray-200 px-3 py-2 z-40 md:rounded-b-[32px]">
      <div class="grid grid-cols-4 text-center">
        <button type="button" onclick="setTab('dashboard')" data-tab="dashboard" class="tab-btn py-1.5 text-[11px] font-extrabold text-gray-700">Dashboard</button>
        <button type="button" onclick="setTab('products')" data-tab="products" class="tab-btn py-1.5 text-[11px] font-extrabold text-gray-700">Dagangan</button>
        <button type="button" onclick="setTab('orders')" data-tab="orders" class="tab-btn py-1.5 text-[11px] font-extrabold text-gray-700">Pesanan</button>
        <button type="button" onclick="setTab('chat')" data-tab="chat" class="tab-btn py-1.5 text-[11px] font-extrabold text-gray-700">Chat &amp; Info</button>
      </div>
    </nav>

    <!-- Modal Tambah/Edit Produk -->
    <div id="prod-modal" class="hidden fixed inset-0 z-50 bg-black/50 flex items-end sm:items-center justify-center p-0 sm:p-4">
      <div class="bg-white rounded-t-3xl sm:rounded-3xl w-full max-w-[480px] max-h-[90vh] overflow-y-auto p-5 shadow-2xl">
        <div class="flex items-center justify-between mb-3">
          <h2 id="prod-modal-title" class="text-lg font-extrabold">Edit Dagangan</h2>
          <button type="button" onclick="closeProdModal()" class="text-2xl font-bold text-gray-400">&times;</button>
        </div>
        <form onsubmit="saveProduct(event)" class="space-y-3 text-xs">
          <input type="hidden" id="prod-id" />
          <div class="flex items-center gap-3 bg-[#f4f8f0] p-3 rounded-2xl border border-[#cde0bd]">
            <img id="prod-preview" src="" alt="Preview" class="w-20 h-20 rounded-xl object-cover bg-white border shrink-0" />
            <div class="flex-1 space-y-1.5">
              <label class="block font-extrabold text-[#254911]">Ubah Gambar Dagangan</label>
              <input type="file" accept="image/*" onchange="handleImageUpload(event)" class="block w-full text-[11px]" />
              <input id="prod-photo" type="text" placeholder="Atau URL / path gambar" oninput="updatePreviewFromInput()" class="w-full border rounded-xl px-2.5 py-1.5 bg-white" />
            </div>
          </div>

          <div class="grid grid-cols-2 gap-2.5">
            <div>
              <label class="font-extrabold block mb-1">Nama Produk</label>
              <input id="prod-name" type="text" required class="w-full border rounded-xl px-3 py-2 font-semibold" />
            </div>
            <div>
              <label class="font-extrabold block mb-1">Harga (Rp)</label>
              <input id="prod-price" type="number" min="0" required class="w-full border rounded-xl px-3 py-2 font-semibold" />
            </div>
          </div>

          <div class="grid grid-cols-2 gap-2.5">
            <div>
              <label class="font-extrabold block mb-1">Satuan</label>
              <input id="prod-unit" type="text" required placeholder="1 kg" class="w-full border rounded-xl px-3 py-2" />
            </div>
            <div>
              <label class="font-extrabold block mb-1">Stok (Tray/Pack)</label>
              <input id="prod-stock" type="number" min="0" value="50" class="w-full border rounded-xl px-3 py-2" />
            </div>
          </div>

          <div>
            <label class="font-extrabold block mb-1">Subtitle</label>
            <input id="prod-subtitle" type="text" required class="w-full border rounded-xl px-3 py-2" />
          </div>

          <div>
            <label class="font-extrabold block mb-1">Tag (pisah koma)</label>
            <input id="prod-tags" type="text" value="Semua, Ayam" class="w-full border rounded-xl px-3 py-2" />
          </div>

          <div>
            <label class="font-extrabold block mb-1">Deskripsi</label>
            <textarea id="prod-desc" rows="2" class="w-full border rounded-xl px-3 py-2"></textarea>
          </div>

          <div class="flex justify-end gap-2 pt-2">
            <button type="button" onclick="closeProdModal()" class="px-4 py-2 rounded-xl bg-gray-100 font-bold">Batal</button>
            <button type="submit" class="px-5 py-2 rounded-xl bg-[#558b2f] text-white font-extrabold">Simpan</button>
          </div>
        </form>
      </div>
    </div>
  </div>

  <script>
    const STORAGE_KEY = 'ajm_katalog_telur_v10';
    const COURIER_STAGES = [
      'Pesanan Diterima',
      'Dikemas Tray Anti-Pecah',
      'Dijemput Kurir AJM',
      'Dalam Perjalanan ke Alamat',
      'Tiba di Tujuan'
    ];

    const DEFAULT_PRODUCTS = [
      { id: 'telur-a', name: 'Telur A', subtitle: 'Ayam negeri · Premium · 1 kg', tags: ['Semua', 'Ayam', 'Premium'], price: 30000, stock: 80, unit: '1 kg', rating: 5, photo: '', desc: 'Produk grade A.' },
      { id: 'telur-b', name: 'Telur B', subtitle: 'Ayam negeri · Standard · 1 kg', tags: ['Semua', 'Ayam'], price: 26000, stock: 120, unit: '1 kg', rating: 4, photo: '', desc: 'Produk harian ekonomis.' },
      { id: 'telur-bebek', name: 'Telur Bebek', subtitle: 'Bebek · Standard · 10 butir', tags: ['Semua', 'Bebek'], price: 38000, stock: 45, unit: '10 butir', rating: 5, photo: '', desc: 'Produk bebek.' },
      { id: 'telur-puyuh', name: 'Telur Puyuh', subtitle: 'Puyuh · Standard · 30 butir', tags: ['Semua', 'Puyuh'], price: 24000, stock: 60, unit: '30 butir', rating: 5, photo: '', desc: 'Produk puyuh.' }
    ];

    let activeTab = 'dashboard';
    let db = loadDB();

    function cloneProducts() {
      return DEFAULT_PRODUCTS.map(p => ({ ...p, tags: [...p.tags] }));
    }

    function loadDB() {
      try {
        const raw = JSON.parse(localStorage.getItem(STORAGE_KEY) || '{}');
        return {
          ...raw,
          products: Array.isArray(raw.products) && raw.products.length ? raw.products : cloneProducts(),
          orders: Array.isArray(raw.orders) ? raw.orders : [],
          chatMessages: Array.isArray(raw.chatMessages) ? raw.chatMessages : [],
          notifications: Array.isArray(raw.notifications) ? raw.notifications : [],
          storeInfo: raw.storeInfo || { name: 'Ayam Jaya Mandiri', phone: '0812-0000-0000', promo: 'Update stok & pengiriman harian' }
        };
      } catch {
        return {
          products: cloneProducts(),
          orders: [],
          chatMessages: [],
          notifications: [],
          storeInfo: { name: 'Ayam Jaya Mandiri', phone: '', promo: '' }
        };
      }
    }

    function saveDB() {
      localStorage.setItem(STORAGE_KEY, JSON.stringify(db));
    }

    function fmt(n) { return 'Rp ' + Number(n || 0).toLocaleString('id-ID'); }
    function esc(s) { return String(s ?? '').replace(/&/g,'&amp;').replace(/</g,'&lt;').replace(/>/g,'&gt;').replace(/"/g,'&quot;'); }
    function toast(msg) {
      const el = document.getElementById('toast');
      document.getElementById('toast-text').textContent = msg;
      el.classList.remove('opacity-0', 'pointer-events-none');
      clearTimeout(window.__t);
      window.__t = setTimeout(() => el.classList.add('opacity-0', 'pointer-events-none'), 2400);
    }

    function setTab(tab) { activeTab = tab; render(); }

    function render() {
      document.querySelectorAll('.tab-btn').forEach(b => {
        const on = b.dataset.tab === activeTab;
        b.classList.toggle('text-[#ff8c00]', on);
        b.classList.toggle('text-gray-700', !on);
      });
      const el = document.getElementById('content');
      if (activeTab === 'dashboard') el.innerHTML = renderDashboard();
      else if (activeTab === 'products') el.innerHTML = renderProducts();
      else if (activeTab === 'orders') el.innerHTML = renderOrders();
      else el.innerHTML = renderChatAndInfo();
    }

    function renderDashboard() {
      const omzet = db.orders.reduce((s, o) => s + Number(o.total || 0), 0);
      const refunds = db.orders.filter(o => o.refund && o.refund.status === 'Menunggu Review Admin').length;
      const rated = db.orders.filter(o => o.ratingData?.confirmed);
      const avgRating = rated.length ? (rated.reduce((s, o) => s + o.ratingData.stars, 0) / rated.length).toFixed(1) : '-';
      return `
        <div class="grid grid-cols-2 md:grid-cols-4 gap-3">
          <div class="bg-[#f4f8f0] border border-[#cde0bd] rounded-2xl p-4"><div class="text-[11px] text-gray-500 font-bold">Total Order</div><div class="text-2xl font-extrabold text-[#254911]">${db.orders.length}</div></div>
          <div class="bg-[#f4f8f0] border border-[#cde0bd] rounded-2xl p-4"><div class="text-[11px] text-gray-500 font-bold">Omzet</div><div class="text-lg font-extrabold text-[#254911]">${fmt(omzet)}</div></div>
          <div class="bg-red-50 border border-red-200 rounded-2xl p-4"><div class="text-[11px] text-red-600 font-bold">Refund Pending</div><div class="text-2xl font-extrabold text-red-700">${refunds}</div></div>
          <div class="bg-[#fff8e1] border border-[#ffe082] rounded-2xl p-4"><div class="text-[11px] text-[#e65100] font-bold">Rating Rata-rata</div><div class="text-2xl font-extrabold text-[#e65100]">${avgRating}</div></div>
        </div>
        <div class="bg-white border rounded-2xl p-4 flex flex-wrap items-center justify-between gap-3">
          <div><div class="font-extrabold text-sm">Aksi Cepat</div><div class="text-xs text-gray-500">Kelola produk, stok, status kurir, dan refund.</div></div>
          <div class="flex gap-2">
            <button type="button" onclick="openProdModal()" class="px-4 py-2 rounded-xl bg-[#ff8c00] text-white text-xs font-extrabold">+ Produk Baru</button>
            <button type="button" onclick="setTab('orders')" class="px-4 py-2 rounded-xl bg-[#254911] text-white text-xs font-extrabold">Kelola Order</button>
          </div>
        </div>
      `;
    }

    function renderProducts() {
      return `
        <div class="flex items-center justify-between">
          <div><h2 class="text-base font-extrabold">Daftar Dagangan</h2><p class="text-xs text-gray-500">Edit harga, stok, atau gambar produk.</p></div>
          <button type="button" onclick="openProdModal()" class="px-4 py-2 rounded-xl bg-[#ff8c00] text-white text-xs font-extrabold">+ Tambah</button>
        </div>
        <div class="grid grid-cols-1 md:grid-cols-2 gap-3">
          ${db.products.map((p, i) => `
            <div class="border rounded-2xl p-3 flex gap-3 items-center bg-[#fafcf8]">
              <div class="w-20 h-20 rounded-xl border bg-white shrink-0 overflow-hidden flex items-center justify-center text-[10px] text-gray-400">
                ${p.photo ? `<img src="${esc(p.photo)}" alt="${esc(p.name)}" class="w-full h-full object-cover" />` : 'No Img'}
              </div>
              <div class="flex-1 min-w-0">
                <div class="font-extrabold text-sm truncate">${esc(p.name)}</div>
                <div class="text-[11px] text-gray-500 truncate">${esc(p.subtitle)}</div>
                <div class="text-xs font-extrabold text-[#2e5214] mt-1">${fmt(p.price)} · Stok: ${Number(p.stock ?? 0)}</div>
                <div class="flex gap-2 mt-2">
                  <button type="button" onclick="openProdModal(${i})" class="px-3 py-1 rounded-lg bg-[#eef5e8] text-[#254911] text-[11px] font-extrabold">Edit</button>
                  <button type="button" onclick="deleteProduct(${i})" class="px-2.5 py-1 rounded-lg bg-red-50 text-red-600 text-[11px] font-bold">Hapus</button>
                </div>
              </div>
            </div>
          `).join('')}
        </div>
      `;
    }

    function renderOrders() {
      if (!db.orders.length) return `<div class="border rounded-2xl p-8 text-center text-xs text-gray-500">Belum ada pesanan masuk.</div>`;
      return db.orders.map((o, i) => `
        <div class="border rounded-2xl p-4 bg-[#fafcf8] space-y-2.5">
          <div class="flex justify-between text-xs font-extrabold">
            <span>${esc(o.id)} · ${esc(o.trackingCode || '-')}</span>
            <span class="px-2.5 py-0.5 rounded-full bg-[#e3f2d5] text-[#2e5214]">${esc(o.status)}</span>
          </div>
          <div class="text-xs text-gray-600">${esc(o.courierName || '-')} · Total: <strong>${fmt(o.total)}</strong></div>
          <div class="flex flex-wrap gap-2 items-center">
            <select onchange="updateOrderStatus(${i}, this.value)" class="border rounded-xl px-3 py-1.5 text-xs font-bold bg-white">
              ${COURIER_STAGES.map(s => `<option value="${esc(s)}" ${o.status === s ? 'selected' : ''}>${esc(s)}</option>`).join('')}
            </select>
            ${o.refund ? `
              <span class="text-[11px] font-extrabold text-red-700">Refund: ${esc(o.refund.status)}</span>
              <button type="button" onclick="decideRefund(${i}, 'Disetujui')" class="px-3 py-1 rounded-lg bg-[#558b2f] text-white text-[11px] font-extrabold">Setujui</button>
              <button type="button" onclick="decideRefund(${i}, 'Ditolak')" class="px-3 py-1 rounded-lg bg-red-600 text-white text-[11px] font-extrabold">Tolak</button>
            ` : ''}
          </div>
        </div>
      `).join('');
    }

    function renderChatAndInfo() {
      return `
        <div class="grid grid-cols-1 md:grid-cols-2 gap-4">
          <div class="border rounded-2xl p-4 space-y-3">
            <h2 class="text-sm font-extrabold">Info Toko &amp; Pengumuman</h2>
            <input id="info-name" value="${esc(db.storeInfo.name)}" placeholder="Nama Toko" class="w-full border rounded-xl px-3 py-2 text-xs font-semibold" />
            <input id="info-phone" value="${esc(db.storeInfo.phone)}" placeholder="No. WA Admin" class="w-full border rounded-xl px-3 py-2 text-xs" />
            <textarea id="info-promo" rows="3" placeholder="Promo / catatan" class="w-full border rounded-xl p-3 text-xs">${esc(db.storeInfo.promo)}</textarea>
            <button type="button" onclick="saveStoreInfo()" class="px-4 py-2 rounded-xl bg-[#254911] text-white text-xs font-extrabold">Simpan Info</button>
          </div>
          <div class="border rounded-2xl p-4 flex flex-col h-80">
            <h2 class="text-sm font-extrabold mb-2">Chat Pelanggan</h2>
            <div class="flex-1 overflow-y-auto space-y-2 bg-[#f4f8f0] p-3 rounded-xl text-xs">
              ${db.chatMessages.map(m => `<div class="p-2 rounded-xl ${m.sender === 'admin' ? 'bg-[#254911] text-white ml-6' : 'bg-white border mr-6'}">${esc(m.text)}</div>`).join('')}
            </div>
            <form onsubmit="sendAdminChat(event)" class="flex gap-2 mt-2">
              <input id="admin-chat-input" required placeholder="Balas pelanggan..." class="flex-1 border rounded-xl px-3 py-2 text-xs" />
              <button type="submit" class="px-4 py-2 rounded-xl bg-[#ff8c00] text-white text-xs font-extrabold">Kirim</button>
            </form>
          </div>
        </div>
      `;
    }

    function openProdModal(idx = null) {
      const isEdit = idx !== null && db.products[idx];
      const p = isEdit ? db.products[idx] : { id: '', name: '', subtitle: '', price: 30000, stock: 50, unit: '1 kg', tags: ['Semua', 'Ayam'], photo: '', desc: '' };
      document.getElementById('prod-modal-title').textContent = isEdit ? 'Edit Dagangan' : 'Tambah Dagangan';
      document.getElementById('prod-id').value = isEdit ? String(idx) : '';
      document.getElementById('prod-name').value = p.name;
      document.getElementById('prod-price').value = p.price;
      document.getElementById('prod-unit').value = p.unit;
      document.getElementById('prod-stock').value = p.stock ?? 50;
      document.getElementById('prod-subtitle').value = p.subtitle;
      document.getElementById('prod-tags').value = (p.tags || []).join(', ');
      document.getElementById('prod-photo').value = p.photo || '';
      document.getElementById('prod-desc').value = p.desc || '';
      document.getElementById('prod-preview').src = p.photo || '';
      document.getElementById('prod-modal').classList.remove('hidden');
    }
    function closeProdModal() { document.getElementById('prod-modal').classList.add('hidden'); }
    function updatePreviewFromInput() { document.getElementById('prod-preview').src = document.getElementById('prod-photo').value.trim(); }

    function handleImageUpload(e) {
      const file = e.target.files?.[0];
      if (!file) return;
      const reader = new FileReader();
      reader.onload = () => {
        document.getElementById('prod-photo').value = reader.result;
        document.getElementById('prod-preview').src = reader.result;
      };
      reader.readAsDataURL(file);
    }

    function saveProduct(e) {
      e.preventDefault();
      const idxStr = document.getElementById('prod-id').value;
      const name = document.getElementById('prod-name').value.trim();
      const item = {
        id: idxStr !== '' ? db.products[Number(idxStr)].id : name.toLowerCase().replace(/[^a-z0-9]+/g, '-') + '-' + Date.now().toString().slice(-4),
        name,
        price: Number(document.getElementById('prod-price').value || 0),
        unit: document.getElementById('prod-unit').value.trim(),
        stock: Number(document.getElementById('prod-stock').value || 0),
        subtitle: document.getElementById('prod-subtitle').value.trim(),
        tags: document.getElementById('prod-tags').value.split(',').map(s => s.trim()).filter(Boolean),
        photo: document.getElementById('prod-photo').value.trim(),
        desc: document.getElementById('prod-desc').value.trim(),
        rating: 5
      };
      if (idxStr !== '') db.products[Number(idxStr)] = item;
      else db.products.unshift(item);
      saveDB(); closeProdModal(); render(); toast('Dagangan tersimpan');
    }

    function deleteProduct(i) { db.products.splice(i, 1); saveDB(); render(); toast('Produk dihapus'); }

    function updateOrderStatus(i, status) {
      db.orders[i].status = status;
      db.notifications.unshift({ id: 'n-' + Date.now(), title: 'Update Kurir', body: `${db.orders[i].id}: ${status}`, time: 'Baru saja', read: false });
      saveDB(); render(); toast('Status pesanan diperbarui');
    }

    function decideRefund(i, status) {
      db.orders[i].refund.status = status;
      db.notifications.unshift({ id: 'n-' + Date.now(), title: 'Status Refund', body: `Refund ${db.orders[i].id} ${status}.`, time: 'Baru saja', read: false });
      saveDB(); render(); toast(`Refund ${status}`);
    }

    function saveStoreInfo() {
      db.storeInfo = {
        name: document.getElementById('info-name').value.trim(),
        phone: document.getElementById('info-phone').value.trim(),
        promo: document.getElementById('info-promo').value.trim()
      };
      saveDB(); toast('Info toko disimpan');
    }

    function sendAdminChat(e) {
      e.preventDefault();
      const input = document.getElementById('admin-chat-input');
      const text = input.value.trim();
      if (!text) return;
      const time = new Date().toLocaleTimeString('id-ID', { hour: '2-digit', minute: '2-digit' });
      db.chatMessages.push({ sender: 'admin', text, time });
      db.notifications.unshift({ id: 'n-' + Date.now(), title: 'Balasan Admin', body: text, time, read: false });
      input.value = '';
      saveDB(); render();
    }

    function exportData() {
      const blob = new Blob([JSON.stringify(db, null, 2)], { type: 'application/json' });
      const a = document.createElement('a');
      a.href = URL.createObjectURL(blob);
      a.download = 'ajm-backup.json';
      a.click();
    }

    function importData(e) {
      const file = e.target.files?.[0];
      if (!file) return;
      const reader = new FileReader();
      reader.onload = () => {
        try {
          db = { ...db, ...JSON.parse(reader.result) };
          saveDB(); render(); toast('Data berhasil diimpor');
        } catch { toast('File JSON tidak valid'); }
      };
      reader.readAsText(file);
    }

    render();
  </script>
</body>
</html>
