POS SYSTEM - XAMPP KURULUM REHBERİ
==================================

Bu klasör POS Sistemini XAMPP üzerinde kurmak için gerekli tüm dosyaları içerir.

KURULUM ADIMLARI:
================

1. XAMPP Kurulumu
   - https://www.apachefriends.org/ adresinden XAMPP'i indirin
   - C:\xampp dizinine kurun
   - Apache ve MySQL servislerini başlatın

2. POS System Kurulumu
   - install-xampp.bat dosyasını YÖNETİCİ olarak çalıştırın
   - Kurulum tamamlanana kadar bekleyin

3. SSL Sertifikası (Opsiyonel)
   - create-ssl.bat dosyasını çalıştırın
   - HTTPS erişimi için gerekli

4. Hosts Dosyası Güncellemesi
   - setup-hosts.bat dosyasını YÖNETİCİ olarak çalıştırın
   - pos-local.com domain'i için gerekli

5. Test
   - test-installation.bat dosyasını çalıştırın
   - Tüm bileşenlerin çalıştığını doğrulayın

DOSYALAR:
=========

install-xampp.bat      - Ana kurulum scripti
create-ssl.bat         - SSL sertifikası oluşturma
setup-hosts.bat        - Hosts dosyası güncelleme
test-installation.bat  - Kurulum testi
uninstall.bat         - Sistem kaldırma

config/
├── httpd.conf         - Apache ana konfigürasyonu
├── httpd-vhosts.conf  - Virtual hosts konfigürasyonu
├── php.ini           - PHP konfigürasyonu
├── my.ini            - MySQL konfigürasyonu
└── openssl.cnf       - SSL sertifikası konfigürasyonu

ERİŞİM ADRESLERİ:
================

HTTP:
- http://localhost/pos-system/frontend (Ana sayfa)
- http://localhost/pos-system/api (API)
- http://pos-local.com (Domain ile)

HTTPS:
- https://pos-local.com (SSL sertifikası gerekli)

TEST KULLANICILARI:
==================

admin / admin123      - Sistem yöneticisi
kasiyer1 / admin123   - Kasiyer

SORUN GİDERME:
=============

1. Apache başlamıyor:
   - Port 80 ve 443'ün kullanımda olup olmadığını kontrol edin
   - Skype, IIS gibi servisleri kapatın

2. MySQL başlamıyor:
   - Port 3306'nın kullanımda olup olmadığını kontrol edin
   - my.ini dosyasını kontrol edin

3. API çalışmıyor:
   - PHP hatalarını C:\xampp\logs\pos\php_errors.log dosyasından kontrol edin
   - Composer bağımlılıklarının yüklendiğini kontrol edin

4. Veritabanı bağlantısı yok:
   - MySQL servisinin çalıştığını kontrol edin
   - config/config.php dosyasındaki veritabanı bilgilerini kontrol edin

DESTEK:
=======

Kurulum ile ilgili sorunlar için:
1. test-installation.bat çalıştırın
2. Hata mesajlarını kaydedin
3. C:\xampp\logs\pos\ klasöründeki log dosyalarını kontrol edin

İyi çalışmalar!
