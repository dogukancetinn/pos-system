#!/bin/bash

echo "POS System Database Installation"
echo "================================"

# Check if MySQL is running
if ! pgrep -x "mysqld" > /dev/null; then
    echo "MySQL servisi çalışmıyor. Lütfen MySQL'i başlatın."
    exit 1
fi

echo "MySQL servisi bulundu, veritabanı kurulumu başlıyor..."

# MySQL credentials
MYSQL_USER="root"
read -s -p "MySQL root şifresi (boş bırakabilirsiniz): " MYSQL_PASSWORD
echo

echo
echo "1. Veritabanı oluşturuluyor..."
mysql -u $MYSQL_USER -p$MYSQL_PASSWORD < 01_create_database.sql
if [ $? -ne 0 ]; then
    echo "HATA: Veritabanı oluşturulamadı!"
    exit 1
fi

echo "2. Tablolar oluşturuluyor..."
mysql -u $MYSQL_USER -p$MYSQL_PASSWORD < 02_create_tables.sql
if [ $? -ne 0 ]; then
    echo "HATA: Tablolar oluşturulamadı!"
    exit 1
fi

echo "3. Başlangıç verileri ekleniyor..."
mysql -u $MYSQL_USER -p$MYSQL_PASSWORD < 03_initial_data.sql
if [ $? -ne 0 ]; then
    echo "HATA: Başlangıç verileri eklenemedi!"
    exit 1
fi

echo "4. Test verileri ekleniyor..."
mysql -u $MYSQL_USER -p$MYSQL_PASSWORD < 04_test_data.sql
if [ $? -ne 0 ]; then
    echo "UYARI: Test verileri eklenemedi, devam ediliyor..."
fi

echo "5. İndexler optimize ediliyor..."
mysql -u $MYSQL_USER -p$MYSQL_PASSWORD < 05_indexes_optimization.sql
if [ $? -ne 0 ]; then
    echo "UYARI: İndex optimizasyonu tamamlanamadı, devam ediliyor..."
fi

echo "6. Stored procedure'lar oluşturuluyor..."
mysql -u $MYSQL_USER -p$MYSQL_PASSWORD < 06_stored_procedures.sql
if [ $? -ne 0 ]; then
    echo "UYARI: Stored procedure'lar oluşturulamadı, devam ediliyor..."
fi

echo
echo "================================"
echo "Veritabanı kurulumu tamamlandı!"
echo "================================"
echo
echo "Varsayılan kullanıcılar:"
echo "- admin / admin123 (Yönetici)"
echo "- kasiyer1 / admin123 (Kasiyer)"
echo
echo "Test ürünleri ve örnek satışlar eklendi."
echo
