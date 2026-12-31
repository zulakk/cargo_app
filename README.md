# Карго апп

Гадаадаас ирж буй ачааг бүртгэж, явцыг хянах Flutter апп.

Оюутан: Б. Батзул (23b1num0576)
Тариф: 2500 + 100 × 6 = 3100 ₮/кг (доод үнэ 3000₮)

## Ажиллуулах

&#x20;   flutter pub get
    flutter run

Android дээр ажиллана. Firebase Console дээр Email/Password нэвтрэлт асааж, firestore.rules-ийг Publish хийнэ.

## Туршилтын админ

Утас: 99999999, нууц үг: admin123

## Боломжууд

Хэрэглэгч:

* Нэр, утас, нууц үгээр бүртгүүлж, нэвтэрнэ.
* Трак код, тайлбараар ачаа нэмнэ. «Бүртгүүлсэн» төлөвт засаж, устгана.
* Өөрийн ачаа, төлөвийн түүх, олгогдоогүй ачааны нийт төлбөрийг харна.

Админ:

* Бүх ачааг эзний нэр, утастай харна.
* Трак код, утсаар хайж, төлөвөөр шүүнэ. Төлөв бүрийн тоо харагдана.
* «Агуулахад ирсэн» төлөвт жин бүртгэхэд үнэ автоматаар бодогдоно.
* Бүртгүүлсэн → Агуулахад ирсэн → Тээвэрлэж байна → УБ-д ирсэн → Олгосон дарааллаар нэг алхам урагшлуулна.

## Хавтасны бүтэц

* lib/domain: модель, дүрэм, validator
* lib/data: Firebase Auth, Firestore
* lib/state: Provider
* lib/screens: дэлгэцүүд
* lib/router.dart, lib/redirect.dart: go\_router, ролийн хамгаалалт
* test: unit ба widget тест

## Шийдлүүд

* Утсыг 99999999@cargo.app имэйл болгож Firebase Auth ашигласан. Нууц үгийг Auth hash хэлбэрээр хадгална.
* Трак код нь document ID тул давхардахгүй.
* Төлөв, түүхийг нэг transaction-д бичнэ.
* Эрхийг Firestore Security Rules-ээр хамгаална.

## Нэмэлт сан

firebase\_core, firebase\_auth, cloud\_firestore: өгөгдөл хадгалах, нэвтрэх.

## \## Дэлгэцийн зураг

## <p>

## &#x20; <img src="screenshots/zurag1.png" width="200">

## &#x20; <img src="screenshots/zurag2.png" width="200">

## &#x20; <img src="screenshots/zurag3.png" width="200">

## &#x20; <img src="screenshots/zurag4.png" width="200">

## &#x20; <img src="screenshots/zurag5.png" width="200">

## </p>

## \## Бичлэг

## \[Бичлэг, зураг (Google Drive)](https://drive.google.com/drive/folders/1QYnY\_YAq-I0KynC47vnt-3e3P-cnllPf)

