# Zengin İzolasyon – Hakediş Yönetim Sistemi

Bu proje GitHub + Vercel + Supabase üzerinde çalışacak şekilde hazırlanmış başlangıç uygulamasıdır.

## Özellikler
- E-posta/şifre ile yönetici girişi (açık kayıt ekranı yok)
- Şantiye kartları
- Hakediş kayıtları ve durumları
- İşçilik / malzeme / diğer fatura kayıtları
- Faturaya bağlı veya bağımsız kısmi tahsilatlar
- Aylık şantiye icmali ve yıllık rapor
- Aylık işçilik verisi
- 2026+ Excel sayfa önizlemesi (kesin içe aktarma henüz etkin değil; kaynakta mükerrer kayıt riski var)

## 1. Supabase kurulumu
1. https://supabase.com adresinde yeni proje oluşturun.
2. Project Settings → API bölümünden Project URL ve anon/public key değerlerini alın.
3. SQL Editor bölümünde `supabase/schema.sql` dosyasının tamamını çalıştırın.
4. Authentication → Providers bölümünde Email açık kalsın.
5. Authentication → Users bölümünden yönetici kullanıcısını siz oluşturun. Public sign-up kapalı olmalı.

## 2. GitHub
1. GitHub'da yeni, Private repository oluşturun (ör. `zengin-hakedis-yonetim`).
2. Bu ZIP içeriğini repository'ye yükleyin ve commit edin.

## 3. Vercel
1. https://vercel.com adresinde GitHub ile giriş yapın.
2. Add New → Project ile bu repository'yi seçin.
3. Framework: Vite (otomatik algılanır), Build command `npm run build`, Output directory `dist`.
4. Environment Variables ekleyin:
   - `VITE_SUPABASE_URL` = Supabase Project URL
   - `VITE_SUPABASE_ANON_KEY` = Supabase anon/public key
5. Deploy'a basın. Vercel ücretsiz `*.vercel.app` adresi verir.

## Güvenlik
- `anon/public` key tarayıcıda bulunur; bu normaldir. Güvenlik RLS politikalarıyla sağlanır.
- `service_role` key'i ASLA Vercel değişkenlerine veya GitHub'a koymayın.
- Supabase SQL'deki Row Level Security, her kullanıcının yalnızca kendi `auth.uid()` kayıtlarını okumasını/değiştirmesini sağlar.
- Public kayıt oluşturmayı kapalı tutun; yönetici hesabını Supabase panelinden ekleyin.
- GitHub deposunu Private tutun.

## Yerel çalıştırma
Node.js 20+ kurulu olmalı.
```bash
npm install
cp .env.example .env
# .env içindeki iki değeri Supabase projenizden doldurun
npm run dev
```

## Mevcut Excel verilerinin aktarımı
Kaynak Excel 23 sayfalı ve farklı dönemlerin icmallerini/aylık özetlerini bir arada tutuyor. Bazı faturalar birden fazla aylık sayfada tekrar edebilir. Bu nedenle otomatik aktarım henüz kesin kayıt oluşturmuyor. Önce sayfa ve sütun eşlemesi ile fatura numarası/tarih/tutar bazında mükerrer kontrolü yapılmalı. Yalnızca 2026-01-01 ve sonrası tarihli hareketler aktarılmalı; eski yıllar dışarıda bırakılmalı.
