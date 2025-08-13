<?php
session_start();

// API base URL
$api_base = '/pos-system/api';

// Oturumda kullanıcı bilgisi ve token varsa al
$user = $_SESSION['user'] ?? null;
$token = $_SESSION['token'] ?? null;
?>
<!DOCTYPE html>
<html lang="tr">
<head>
    <meta charset="UTF-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1" />
    <title>POS Sistemi</title>
    <script src="https://cdn.tailwindcss.com"></script>
    <script src="https://code.jquery.com/jquery-3.6.0.min.js"></script>
    <style>
        .loading { display: none; }
        .loading.show { display: flex !important; }
        .hidden { display: none; }
        .show { display: block; }
    </style>
</head>
<body class="bg-gray-100">
    <!-- Loading Spinner -->
    <div id="loading" class="loading fixed inset-0 bg-black bg-opacity-50 flex items-center justify-center z-50">
        <div class="bg-white p-6 rounded-lg">
            <div class="animate-spin rounded-full h-8 w-8 border-b-2 border-blue-600 mx-auto"></div>
            <p class="mt-2 text-gray-600">Yükleniyor...</p>
        </div>
    </div>

    <!-- Login Page -->
    <div id="loginPage" class="<?php echo $user ? 'hidden' : 'show'; ?>">
        <div class="min-h-screen flex items-center justify-center bg-gradient-to-br from-blue-50 to-indigo-100">
            <div class="w-full max-w-md bg-white rounded-lg shadow-lg">
                <div class="p-6 text-center border-b">
                    <h1 class="text-2xl font-bold text-gray-900">POS Sistemi</h1>
                    <p class="text-gray-600 mt-1">Giriş yaparak devam edin</p>
                </div>
                <div class="p-6">
                    <form id="loginForm" class="space-y-4">
                        <div>
                            <label for="username" class="block text-sm font-medium text-gray-700 mb-1">Kullanıcı Adı</label>
                            <input
                                id="username"
                                type="text"
                                class="w-full px-3 py-2 border border-gray-300 rounded-md focus:outline-none focus:ring-2 focus:ring-blue-500"
                                placeholder="Kullanıcı adınızı girin"
                                required
                                autofocus
                            />
                        </div>

                        <div>
                            <label for="password" class="block text-sm font-medium text-gray-700 mb-1">Şifre</label>
                            <input
                                id="password"
                                type="password"
                                class="w-full px-3 py-2 border border-gray-300 rounded-md focus:outline-none focus:ring-2 focus:ring-blue-500"
                                placeholder="Şifrenizi girin"
                                required
                            />
                        </div>

                        <div id="loginError" class="hidden text-red-600 text-sm bg-red-50 p-2 rounded"></div>

                        <button
                            type="submit"
                            class="w-full bg-blue-600 text-white py-2 px-4 rounded-md hover:bg-blue-700 focus:outline-none focus:ring-2 focus:ring-blue-500"
                        >
                            Giriş Yap
                        </button>
                    </form>

                    <div class="mt-6 text-xs text-gray-500 text-center">
                        <p>Test Kullanıcıları:</p>
                        <p>admin / admin123 (Yönetici)</p>
                        <p>kasiyer1 / admin123 (Kasiyer)</p>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <!-- POS Main Page -->
    <div id="posMain" class="<?php echo $user ? 'show' : 'hidden'; ?>">
        <!-- Header -->
        <header class="bg-white shadow-sm border-b">
            <div class="flex justify-between items-center px-6 py-4">
                <div class="flex items-center space-x-4">
                    <h1 class="text-xl font-bold text-gray-900">POS Sistemi</h1>
                    <div class="flex items-center space-x-2">
                        <div class="w-3 h-3 bg-green-500 rounded-full"></div>
                        <span class="text-sm text-gray-600">Çevrimiçi</span>
                    </div>
                </div>
                <div class="flex items-center space-x-4">
                    <span class="text-sm text-gray-600">
                        Kullanıcı: <strong><?php echo htmlspecialchars($user['full_name'] ?? 'Admin'); ?></strong>
                    </span>
                    <button id="logoutBtn" class="text-sm text-red-600 hover:text-red-800">
                        Çıkış Yap
                    </button>
                </div>
            </div>
        </header>

        <!-- Main Content -->
        <div class="flex h-screen pt-16">
            <!-- Left Panel - Product Search -->
            <div class="w-1/2 p-6 bg-white border-r">
                <div class="mb-6">
                    <label for="barcodeSearch" class="block text-sm font-medium text-gray-700 mb-2">
                        🔍 Barkod veya Ürün Adı
                    </label>
                    <div class="flex space-x-2">
                        <input
                            id="barcodeSearch"
                            type="text"
                            class="flex-1 px-3 py-2 border border-gray-300 rounded-md focus:outline-none focus:ring-2 focus:ring-blue-500"
                            placeholder="Barkod okutun veya ürün adı yazın..."
                            autofocus
                        />
                        <button
                            id="searchBtn"
                            class="px-4 py-2 bg-blue-600 text-white rounded-md hover:bg-blue-700"
                        >
                            ARA
                        </button>
                    </div>
                </div>

                <!-- Product List -->
                <div class="bg-gray-50 rounded-lg p-4 h-96 overflow-y-auto">
                    <div class="flex justify-between items-center mb-3">
                        <h3 class="font-medium text-gray-900">Ürün Listesi</h3>
                        <button id="syncWooCommerce" class="px-3 py-1 bg-orange-600 text-white text-sm rounded-md hover:bg-orange-700">
                            🔄 WC'den Çek
                        </button>
                    </div>
                    
                    <div id="syncStatus" class="hidden mb-3 p-2 rounded-md">
                        <div class="flex items-center space-x-2">
                            <div class="animate-spin rounded-full h-4 w-4 border-b-2 border-orange-600"></div>
                            <span class="text-sm">WooCommerce'den ürünler çekiliyor...</span>
                        </div>
                    </div>
                    
                    <div id="productList" class="space-y-2">
                        <p class="text-gray-500 text-center">Ürün aramak için yukarıdaki arama kutusunu kullanın</p>
                    </div>
                </div>
            </div>

            <!-- Right Panel - Cart -->
            <div class="w-1/2 p-6 bg-white">
                <h2 class="text-lg font-bold text-gray-900 mb-4">Sepet</h2>
                
                <div class="bg-gray-50 rounded-lg p-4 h-64 overflow-y-auto mb-4">
                    <div id="cartItems" class="space-y-2">
                        <p class="text-gray-500 text-center">Sepet boş</p>
                    </div>
                </div>

                <div class="bg-gray-100 rounded-lg p-4 mb-4">
                    <div class="space-y-2">
                        <div class="flex justify-between">
                            <span>Ara Toplam:</span>
                            <span id="subtotal">0.00 ₺</span>
                        </div>
                        <div class="flex justify-between">
                            <span>KDV (%18):</span>
                            <span id="taxAmount">0.00 ₺</span>
                        </div>
                        <div class="flex justify-between font-bold text-lg border-t pt-2">
                            <span>GENEL TOPLAM:</span>
                            <span id="total">0.00 ₺</span>
                        </div>
                    </div>
                </div>

                <div class="space-y-2">
                    <h3 class="font-medium text-gray-900">Ödeme Seçenekleri</h3>
                    <div class="grid grid-cols-3 gap-2">
                        <button id="cashPayment" class="p-3 bg-green-600 text-white rounded-md hover:bg-green-700 disabled:opacity-50" disabled>
                            💵 NAKİT<br><small>F1</small>
                        </button>
                        <button id="cardPayment" class="p-3 bg-blue-600 text-white rounded-md hover:bg-blue-700 disabled:opacity-50" disabled>
                            💳 POS KART<br><small>F2</small>
                        </button>
                        <button id="creditPayment" class="p-3 bg-purple-600 text-white rounded-md hover:bg-purple-700 disabled:opacity-50" disabled>
                            💳 KREDİ KART<br><small>F3</small>
                        </button>
                    </div>
                </div>
            </div>
        </div>

        <!-- Bottom Panel - Shortcuts -->
        <div class="fixed bottom-0 left-0 right-0 bg-white border-t p-4">
            <div class="flex space-x-4 justify-center">
                <button class="px-4 py-2 bg-gray-600 text-white rounded-md hover:bg-gray-700">F5 Yeni Satış</button>
                <button class="px-4 py-2 bg-red-600 text-white rounded-md hover:bg-red-700">F6 İptal</button>
                <button class="px-4 py-2 bg-yellow-600 text-white rounded-md hover:bg-yellow-700">F7 Geçmiş</button>
                <button class="px-4 py-2 bg-indigo-600 text-white rounded-md hover:bg-indigo-700">F8 Rapor</button>
            </div>
        </div>
    </div>

<script>
    // Global variables
    let cart = [];
    let currentUser = <?php echo json_encode($user ?: null); ?> || null;
    if (currentUser) {
        currentUser.token = <?php echo json_encode($token ?: null); ?>;
    }

    // API helper function
    async function apiCall(endpoint, method = 'GET', data = null) {
        const headers = {
            'Content-Type': 'application/json'
        };

        if (currentUser && currentUser.token) {
            headers['Authorization'] = 'Bearer ' + currentUser.token;
        }

        const options = {
            method,
            headers,
        };

        if (data) {
            options.body = JSON.stringify(data);
        }

        try {
            const response = await fetch('<?php echo $api_base; ?>' + endpoint, options);
            return await response.json();
        } catch (error) {
            console.error('API Error:', error);
            return { success: false, error: { message: 'Bağlantı hatası' } };
        }
    }

    // Login functionality
    $('#loginForm').on('submit', async function(e) {
        e.preventDefault();

        const username = $('#username').val();
        const password = $('#password').val();

        $('#loading').addClass('show');

        const result = await apiCall('/auth/login', 'POST', { username, password });

        $('#loading').removeClass('show');

        if (result.success) {
            currentUser = {
                ...result.data.user,
                token: result.data.token
            };

            // Oturumu server tarafına bildirmek için AJAX çağrısı
            await $.post('set_session.php', {
                user: JSON.stringify(result.data.user),
                token: result.data.token
            });

            $('#loginPage').removeClass('show').addClass('hidden');
            $('#posMain').removeClass('hidden').addClass('show');
            loadProductList();
        } else {
            $('#loginError').removeClass('hidden').text(result.error.message || 'Giriş başarısız');
        }
    });

    // Logout functionality
    $('#logoutBtn').on('click', async function() {
        // Oturumu temizlemek için servera istek at
        await $.post('logout.php');

        currentUser = null;
        cart = [];
        $('#posMain').removeClass('show').addClass('hidden');
        $('#loginPage').removeClass('hidden').addClass('show');
        $('#username').val('');
        $('#password').val('');
    });

    // Product search
    $('#barcodeSearch').on('keypress', function(e) {
        if (e.which === 13) {
            searchProduct();
        }
    });

    $('#searchBtn').on('click', searchProduct);

    async function searchProduct() {
        const query = $('#barcodeSearch').val().trim();
        if (!query) return;

        $('#loading').addClass('show');

        const result = await apiCall('/products/search/' + encodeURIComponent(query));

        $('#loading').removeClass('show');

        if (result.success) {
            addToCart(result.data);
            $('#barcodeSearch').val('').focus();
        } else {
            alert('Ürün bulunamadı: ' + query);
        }
    }

    // Cart functions
    function addToCart(product) {
        const existingItem = cart.find(item => item.id === product.id);
        if (existingItem) {
            existingItem.quantity += 1;
        } else {
            cart.push({
                id: product.id,
                title: product.title,
                price: parseFloat(product.price),
                quantity: 1
            });
        }
        updateCartDisplay();
    }

    function updateCartDisplay() {
        const cartItemsDiv = $('#cartItems');
        if (cart.length === 0) {
            cartItemsDiv.html('<p class="text-gray-500 text-center">Sepet boş</p>');
            $('#cashPayment, #cardPayment, #creditPayment').prop('disabled', true);
        } else {
            let html = '';
            cart.forEach((item, index) => {
                const lineTotal = item.price * item.quantity;
                html += `
                    <div class="flex justify-between items-center bg-white p-2 rounded">
                        <div class="flex-1">
                            <div class="font-medium">${item.title}</div>
                            <div class="text-sm text-gray-600">${item.quantity} x ${item.price.toFixed(2)} ₺</div>
                        </div>
                        <div class="flex items-center space-x-2">
                            <span class="font-medium">${lineTotal.toFixed(2)} ₺</span>
                            <button onclick="removeFromCart(${index})" class="text-red-600 hover:text-red-800">×</button>
                        </div>
                    </div>
                `;
            });
            cartItemsDiv.html(html);
            $('#cashPayment, #cardPayment, #creditPayment').prop('disabled', false);
        }
        updateCartSummary();
    }

    function removeFromCart(index) {
        cart.splice(index, 1);
        updateCartDisplay();
    }

    function updateCartSummary() {
        const subtotal = cart.reduce((sum, item) => sum + (item.price * item.quantity), 0);
        const taxAmount = subtotal * 0.18;
        const total = subtotal + taxAmount;

        $('#subtotal').text(subtotal.toFixed(2) + ' ₺');
        $('#taxAmount').text(taxAmount.toFixed(2) + ' ₺');
        $('#total').text(total.toFixed(2) + ' ₺');
    }

    // Payment buttons
    $('#cashPayment').on('click', function() {
        if (cart.length === 0) return;
        const total = parseFloat($('#total').text().replace(' ₺', ''));
        const cashReceived = prompt('Alınan nakit tutarı:', total.toFixed(2));

        if (cashReceived && parseFloat(cashReceived) >= total) {
            const change = parseFloat(cashReceived) - total;
            alert(`Ödeme tamamlandı!\nPara üstü: ${change.toFixed(2)} ₺`);
            completeSale('cash', { cash_received: parseFloat(cashReceived), cash_change: change });
        } else if (cashReceived) {
            alert('Yetersiz tutar!');
        }
    });

    $('#cardPayment').on('click', function() {
        if (cart.length === 0) return;
        alert('POS kart ödeme özelliği yakında aktif olacak.');
    });

    $('#creditPayment').on('click', function() {
        if (cart.length === 0) return;
        alert('Kredi kartı ödeme özelliği yakında aktif olacak.');
    });

    async function completeSale(paymentType, paymentData) {
        $('#loading').addClass('show');

        const saleData = {
            idempotency_key: 'sale_' + Date.now(),
            terminal_id: 1,
            items: cart.map(item => ({
                product_id: item.id,
                quantity: item.quantity,
                unit_price: item.price,
                discount_amount: 0
            })),
            discount_amount: 0,
            payment_type: paymentType,
            payment_data: paymentData
        };

        const result = await apiCall('/sales/create', 'POST', saleData);

        $('#loading').removeClass('show');

        if (result.success) {
            cart = [];
            updateCartDisplay();
            alert('Satış başarıyla tamamlandı!\nFiş No: ' + result.data.sale_number);
        } else {
            alert('Satış hatası: ' + result.error.message);
        }
    }

    // WooCommerce sync
    $('#syncWooCommerce').on('click', async function() {
        const $button = $(this);
        const originalText = $button.html();

        $('#syncStatus').removeClass('hidden');
        $button.prop('disabled', true).text('Çekiliyor...');

        try {
            const result = await apiCall('/products/sync', 'POST', {
                idempotency_key: 'sync_' + Date.now(),
                force_full_sync: true
            });

            $('#syncStatus').addClass('hidden');
            $button.prop('disabled', false).html(originalText);

            if (result.success) {
                showNotification('WooCommerce senkronizasyonu tamamlandı! ' + (result.data.synced_products || 0) + ' ürün güncellendi.', 'success');
                loadProductList();
            } else {
                throw new Error(result.error?.message || 'Bilinmeyen hata');
            }
        } catch (error) {
            $('#syncStatus').addClass('hidden');
            $button.prop('disabled', false).html(originalText);
            showNotification('Senkronizasyon hatası: ' + error.message, 'error');
            console.error('Sync error:', error);
        }
    });

    // Load product list
    async function loadProductList() {
        try {
            const result = await apiCall('/products?limit=20&active=true');
            if (result.success && result.data.products.length > 0) {
                let html = '';
                result.data.products.forEach(product => {
                    html += `
                        <div class="flex justify-between items-center bg-white p-2 rounded cursor-pointer hover:bg-gray-50"
                            onclick="addToCart({id: ${product.id}, title: '${product.title.replace(/'/g, "\\'")}', price: ${product.price}})">
                            <div>
                                <div class="font-medium text-sm">${product.title}</div>
                                <div class="text-xs text-gray-600">Stok: ${product.stock_qty}</div>
                            </div>
                            <div class="text-sm font-medium">${parseFloat(product.price).toFixed(2)} ₺</div>
                        </div>
                    `;
                });
                $('#productList').html(html);
            } else {
                $('#productList').html('<p class="text-gray-500 text-center">Ürün bulunamadı</p>');
            }
        } catch (error) {
            console.error('Product list loading error:', error);
        }
    }

    // Notifications
    function showNotification(message, type = 'info') {
        const bgColor = type === 'success' ? 'bg-green-500' : type === 'error' ? 'bg-red-500' : 'bg-blue-500';

        const notification = $(`
            <div class="fixed top-4 right-4 ${bgColor} text-white px-4 py-2 rounded-md shadow-lg z-50">
                ${message}
            </div>
        `);

        $('body').append(notification);

        setTimeout(() => {
            notification.fadeOut(() => notification.remove());
        }, 3000);
    }

    $(document).ready(function() {
        if (currentUser) {
            $('#barcodeSearch').focus();
            loadProductList();
        }
    });
</script>
</body>
</html>
