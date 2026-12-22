# RideMate pilot: privacy / KVKK notice draft

> **DRAFT — NOT APPROVED, NOT PUBLISHED. LEGAL REVIEW REQUIRED.** Prepared 2026-12-22 from the
> code of both repositories. It is not legal advice and claims no compliance. Every `[…]` is a
> decision for the owner or their adviser; nothing in brackets has been assumed.

## 1. What the pilot actually does

| Data | Where it comes from | Why the product uses it | Who else sees it |
|---|---|---|---|
| Phone number, verification time | Member | Sign-in; one account per number | Operator only. Never shown to another member |
| Display name and initials | Member | Identifies people on a journey | Other signed-in members: a driver's in search results, a passenger's to the driver they asked |
| Published routes: start and end place, date, time, seats, preferences | Driver | Matching | Signed-in members who search that route |
| Seat requests and their decisions, with times | Passenger, driver | Arranging the journey | The two members involved |
| Trip start, completion and abort times | Driver | Journey state | The driver and passengers of that journey |
| Rating (1–5) given after a journey | Member | Feedback between the two; no public score or average | The member who wrote it, the member it is about once released, and the operator |
| Passcodes | Generated | Sign-in; valid 5 minutes | The operator reads the code and passes it to the member **by hand** |
| Session records: platform and times. Tokens are stored only as hashes | App, server | Keeping members signed in | Operator |
| IP address in web-server access logs; used in rate limiting | Network | Security and abuse limits | Operator, hosting provider |
| Database backups containing the account and journey data above | Server | Recovery | Operator |
| Invite and acknowledgement list | Operator, outside the app | Deciding who may join | Operator |

**Not collected by this build:** device location, contacts, photos, identity documents, payment
data, messages, advertising identifiers, analytics or crash reports. The Android app requests
only internet access. The session credential stays in the phone's encrypted storage and out of
Android backups.

**Current time limits in the code:** passcode 5 minutes; access token 15 minutes; a session ends
after 30 days unused or 90 days in total. **There is no automatic deletion** of accounts, routes,
requests, trips or ratings, and **no in-app account deletion**. Ubuntu's default keeps nginx logs
for about 14 days; confirm it on the real host.

## 2. Decisions needed before publishing

- [ ] Legal name and address of the data controller (Velora is a brand; who is the controller?)
- [ ] Legal basis for each purpose, and whether any item needs explicit consent
- [ ] Hosting provider and country; what the notice must say if the server is outside Türkiye
- [ ] The channel used to relay codes (phone call, SMS or a messaging app) and that provider's role
- [ ] Retention period for: accounts and journeys, access logs, backups, the acknowledgement list
- [ ] What happens to all data when the pilot ends
- [ ] How a deletion or access request is handled, by whom and how fast. **Deletion is manual
      today and has no tool**; the first request needs an engineer
- [ ] Minimum age for testers
- [ ] Whether a controller registration (VERBİS) applies
- [ ] Ride-sharing terms, liability and insurance, a separate question from privacy
- [ ] Contact address: `hello@uselunexa.com` today
- [ ] Final Turkish text, and an English version if any tester needs one

## 3. Working text (Turkish)

> **TASLAK — onaylanmadı.** Hukuki inceleme olmadan yayımlanmamalı veya gönderilmemelidir.

**RideMate pilot aydınlatma metni**

**Veri sorumlusu:** [ad/unvan, adres]. İletişim: [hello@uselunexa.com — onaylanacak].

**Bu bir pilottur.** RideMate, davetli küçük bir grupla İstanbul'da deneniyor.

**İşlediğimiz veriler:** telefon numaranız; seçtiğiniz görünen ad; yayımladığınız güzergâhlar
(kalkış ve varış yeri, tarih, saat, koltuk sayısı, tercihler); koltuk istekleriniz ve yanıtları;
yolculuğun başlama ve bitiş zamanları; verdiğiniz puanlar; oturum kayıtları; sunucu erişim
kayıtlarındaki IP adresiniz.

**İşlemediğimiz veriler:** Uygulama konumunuzu, rehberinizi, fotoğraflarınızı, kimlik belgenizi
veya ödeme bilginizi almaz; reklam ya da analiz aracı içermez.

**Neden:** giriş yapabilmeniz, güzergâhların eşleşmesi, yolculuğun düzenlenmesi ve hizmetin
güvenliği için. Hukuki sebep: [hukuki incelemede belirlenecek].

**Kim görür:** Görünen adınızı, ilgili güzergâh veya istek üzerinden diğer üyeler görür. Verdiğiniz puanı, puanladığınız üye
görebilir. Telefon
numaranız diğer üyelere gösterilmez. Pilotu yürüten kişi, hizmeti işletmek için verilere
erişebilir. Giriş kodunuzu size [kanal] üzerinden elle iletir.

**Nerede saklanır, kime aktarılır:** [barındırma sağlayıcısı ve ülke; varsa aktarımın dayanağı].

**Ne kadar saklanır:** [her veri grubu için süre; pilot bitince ne olacağı].

**Haklarınız ve başvuru:** [KVKK kapsamındaki haklar — hukuki metin]. Başvuru: [adres].

**Onay kaydı:** [bilgilendirme/okudum ifadesi; rıza gerekiyorsa ayrı metin].

## 4. After approval

1. Publish the approved text at `https://uselunexa.com/privacy/ridemate` and
   `https://uselunexa.com/tr/privacy/ridemate`. Both answered `404` on 2026-12-22.
2. Send each invited tester the link **before** their number is used for a code.
3. Keep, privately and outside Git: number, notice version, date and channel of the
   acknowledgement. Relay codes only to numbers on that list.
