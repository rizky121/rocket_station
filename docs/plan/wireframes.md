# Module Wireframes — Rocket Station

---

## 1. Finance Module

### 1-A. Finance Dashboard

```
┌─────────────────────────────────────────────────────────────────┐
│  💰 Finance                              [+ Add Record]  [Report]│
├───────────────┬─────────────────────────────────────────────────┤
│ May 2026      │  Summary Cards                                   │
│ ◀  ▶          ├──────────────┬──────────────┬───────────────────┤
│               │ Total Income │ Total Expense│     Net           │
│ Quick Nav:    │ Rp 10.000.000│ Rp 6.500.000 │   Rp 3.500.000   │
│ • Records     ├──────────────┴──────────────┴───────────────────┤
│ • Plannings   │  Expense by Category          [monthly ▼]       │
│ • Savings     │  ████████ Food & Bev       Rp 1.200.000         │
│ • Insurance   │  █████    Transport        Rp   500.000         │
│ • Investments │  ████     Housing          Rp   800.000         │
│ • Loans       │  ───────────────────────────────────────────    │
│ • Taxes       │  Planning Compliance                            │
│ • Reports     │  Monthly Food  ████████░░░░  80%  Rp1.2/1.5M   │
│               │  Transport     ██████░░░░░░  60%  Rp 500/800K  │
└───────────────┴─────────────────────────────────────────────────┘
```

### 1-B. Records List

```
┌─────────────────────────────────────────────────────────────────┐
│  Records                   [income|expense|all] [May 2026 ▼]    │
│  Search: [________________________]  Filter: [category ▼]       │
├──────────┬──────────────────────┬───────────┬──────────┬───────┤
│ Date     │ Description          │ Category  │ Account  │Amount │
├──────────┼──────────────────────┼───────────┼──────────┼───────┤
│ 01 May   │ Monthly Salary       │ Salary    │ BCA      │+10.0M │
│ 03 May   │ Grab Food            │ Food      │ GoPay    │ -45K  │
│ 05 May   │ Pertamina            │ Transport │ Cash     │-200K  │
│ 06 May   │ Netflix              │ Subscript │ BCA CC   │-186K  │
├──────────┴──────────────────────┴───────────┴──────────┴───────┤
│  [< Prev]                                            [Next >]   │
└─────────────────────────────────────────────────────────────────┘
```

### 1-C. Add / Edit Record

```
┌─────────────────────────────────────────────────────┐
│  New Record                                   [✕]   │
├─────────────────────────────────────────────────────┤
│  Type:  ( ) Income   (•) Expense   ( ) Transfer     │
│                                                     │
│  Category:  [Food & Beverage          ▼]            │
│  Account:   [BCA Savings              ▼]            │
│  Amount:    [Rp ___________________]                │
│  Date:      [2026-05-06] [10:30]                    │
│  Reference: [________________________]              │
│  Description:[_______________________________]      │
│  Attach:    [📎 Upload receipt]                     │
│                                                     │
│  From template? [Select template... ▼]              │
│                                                     │
│          [Cancel]          [Save Record]            │
└─────────────────────────────────────────────────────┘
```

### 1-D. Report View

```
┌─────────────────────────────────────────────────────────────────┐
│  Financial Report          [Daily|Weekly|Monthly|Yearly]        │
│  Period: [May 2026 ▼]           [Generate] [↓ PDF] [↓ Excel]   │
├─────────────────────────────────────────────────────────────────┤
│  Income: Rp 10.000.000    Expense: Rp 6.500.000    Net: +3.5M  │
│                                                                 │
│  Income Breakdown          │  Expense Breakdown                 │
│  ─────────────────         │  ──────────────────                │
│  Salary        9.000.000   │  Food          1.200.000           │
│  Freelance     1.000.000   │  Housing         800.000           │
│                            │  Transport       500.000           │
│                            │  Other         4.000.000           │
│                                                                 │
│  Savings Progress:  Rp 500.000 contributed this month           │
│  Investments:       Rp 25.000.000 total value                   │
│  Loans outstanding: Rp  5.000.000                               │
└─────────────────────────────────────────────────────────────────┘
```

### 1-E. Record Template List

```
┌─────────────────────────────────────────────────────────────────┐
│  Record Templates                          [+ New Template]     │
├────────────────────┬─────────┬────────────┬──────────┬─────────┤
│ Name               │ Type    │ Category   │ Amount   │Recurring│
├────────────────────┼─────────┼────────────┼──────────┼─────────┤
│ Monthly Salary     │ Income  │ Salary     │ 10.000K  │ Monthly │
│ Netflix            │ Expense │ Subscript. │    186K  │ Monthly │
│ Gym Membership     │ Expense │ Healthcare │    300K  │ Monthly │
│ Freelance Project  │ Income  │ Freelance  │      —   │  None   │
└────────────────────┴─────────┴────────────┴──────────┴─────────┘
```

---

## 2. Asset Module

### 2-A. Asset Dashboard

```
┌─────────────────────────────────────────────────────────────────┐
│  🗂 Assets                                    [+ Add Asset]      │
├──────────────────────────┬──────────────────────────────────────┤
│ [Digital] [Physical]     │  Summary                             │
│                          │  Total Assets: 24   Net Value: 215M  │
│ Digital (12)             ├──────────────────────────────────────┤
│  📱 Subscriptions    8   │  ⏰ Upcoming Reminders               │
│  🔑 Licenses         3   │  ───────────────────────────────     │
│  🌐 Online Accounts  1   │  Netflix renewal    in  3 days  [!]  │
│                          │  Car service due    in  7 days       │
│ Physical (12)            │  Adobe CC expires   in 14 days  [!]  │
│  🚗 Vehicles         2   │  STNK renewal       in 30 days       │
│  🏠 Real Estate      1   │                                      │
│  🏠 Household        6   │  [View All Reminders]                │
│  🔧 Equipment        3   │                                      │
└──────────────────────────┴──────────────────────────────────────┘
```

### 2-B. Asset List (Digital tab)

```
┌─────────────────────────────────────────────────────────────────┐
│  Assets › Digital Subscriptions          [+ New Subscription]   │
│  Search: [_____________________]  Status: [active ▼]            │
├─────────────────┬──────────────┬──────────┬───────────┬────────┤
│ Name            │ Provider     │ Billing  │ Next Bill │ Status │
├─────────────────┼──────────────┼──────────┼───────────┼────────┤
│ Netflix Premium │ Netflix Inc. │ 186K/mo  │ 09 May    │ active │
│ Adobe CC        │ Adobe Inc.   │ 350K/mo  │ 15 May    │ active │
│ Spotify         │ Spotify AB   │  69K/mo  │ 20 May    │ active │
│ GitHub Pro      │ GitHub Inc.  │ 42K/mo   │ 01 Jun    │ active │
├─────────────────┴──────────────┴──────────┴───────────┴────────┤
│  [< Prev]                                           [Next >]    │
└─────────────────────────────────────────────────────────────────┘
```

### 2-C. Asset Detail (Vehicle)

```
┌─────────────────────────────────────────────────────────────────┐
│  🚗 Toyota Avanza 2020               [Edit] [Delete]            │
├──────────────────────────┬──────────────────────────────────────┤
│ [Photo placeholder]      │  Brand:         Toyota               │
│                          │  Model:         Avanza 1.3 G         │
│                          │  Year:          2020                 │
│                          │  Plate:         B 1234 ABC           │
│                          │  Condition:     Good                 │
│                          │  Purchase Price: Rp 180.000.000      │
│                          │  Current Value:  Rp 155.000.000      │
│                          │  Warranty exp:  2026-12-31           │
│                          │  Location:      Garage               │
├──────────────────────────┴──────────────────────────────────────┤
│ [Reminders]  [Service Records]  [Valuations]  [Documents]       │
├─────────────────────────────────────────────────────────────────┤
│  Service Records                          [+ Add Service]       │
│  15 Mar 2026  Routine service   Bengkel Auto   Rp 500.000       │
│  10 Sep 2025  Tire replacement  Bridgestone    Rp 2.400.000     │
└─────────────────────────────────────────────────────────────────┘
```

### 2-D. Reminder Inbox

```
┌─────────────────────────────────────────────────────────────────┐
│  ⏰ Reminders                 [All|Pending|Sent|Dismissed]       │
│  Filter: [renewal|service|expiration|custom ▼]                  │
├────────┬──────────────────────┬────────────┬──────────┬────────┤
│ Type   │ Asset                │ Due        │ Status   │Actions │
├────────┼──────────────────────┼────────────┼──────────┼────────┤
│ Renew  │ Netflix Premium      │ in  3 days │ pending  │[✓][zz] │
│ Expire │ Adobe CC License     │ in 14 days │ pending  │[✓][zz] │
│ Service│ Toyota Avanza        │ in  7 days │ pending  │[✓][zz] │
│ Renew  │ STNK B 1234 ABC      │ in 30 days │ pending  │[✓][zz] │
│ Expire │ Home Warranty        │  3 days ago│ sent     │   —    │
└────────┴──────────────────────┴────────────┴──────────┴────────┘
  [✓] Dismiss   [zz] Snooze
```

---

## 3. Circle Module

### 3-A. Circle Dashboard

```
┌─────────────────────────────────────────────────────────────────┐
│  👥 Circle                                  [+ Add Contact]      │
├──────────────────────────┬──────────────────────────────────────┤
│ Groups                   │  Recent Contacts                     │
│ ─────────                │  ───────────────                     │
│ 👨‍👩‍👧 Family         12   │  [AV] Andi Wijaya     Friend  2d ago  │
│ 👫 Friends        48   │  [SR] Sari Rahayu     Family  5d ago  │
│ 💼 Colleagues     23   │  [BD] Budi Darmawan   Work    1w ago  │
│ 🏘 Community       7   │                                       │
│ ─────────────────────    │  Upcoming Events                     │
│ [+ New Group]            │  ─────────────                       │
│                          │  12 May  Family Dinner   5 people    │
│ All Contacts: 90         │  20 May  Team Meeting   12 people    │
│                          │  01 Jun  Arya's Bday     8 people    │
└──────────────────────────┴──────────────────────────────────────┘
```

### 3-B. Contact List

```
┌─────────────────────────────────────────────────────────────────┐
│  Contacts                                   [+ Add Contact]     │
│  Search: [_____________________]   Group: [All Groups ▼]        │
├────┬───────────────────────┬──────────────┬─────────┬──────────┤
│    │ Name                  │ Groups       │ Company │ Last talk │
├────┼───────────────────────┼──────────────┼─────────┼──────────┤
│[AV]│ Andi Vijaya           │ Friend       │ PT XYZ  │ 2d ago   │
│[SR]│ Sari Rahayu           │ Family       │  —      │ 5d ago   │
│[BD]│ Budi Darmawan         │ Colleague    │ PT ABC  │ 1w ago   │
│[RN]│ Rina Nugroho          │ Friend, Comm.│  —      │ 2w ago   │
├────┴───────────────────────┴──────────────┴─────────┴──────────┤
│  [< Prev]                                           [Next >]    │
└─────────────────────────────────────────────────────────────────┘
```

### 3-C. Contact Detail

```
┌─────────────────────────────────────────────────────────────────┐
│  [Avatar]  Andi Vijaya                     [Edit] [Delete]      │
│            andi@email.com  |  +62 812-xxxx  |  PT XYZ          │
├──────────────────────────┬──────────────────────────────────────┤
│ Groups: Friend, Colleague │  🎂 DOB: 15 March 1990              │
│ [+ Add to group]          │  📍 Jakarta Selatan                 │
│                           │  💼 Senior Developer @ PT XYZ       │
│ Relationships:            │  🌐 andi.dev                        │
│  Spouse: Sari Rahayu      │  [IG] [LI] [TW]                    │
│  [+ Add relationship]     │                                     │
├──────────────────────────┴──────────────────────────────────────┤
│  [Interactions]  [Events]  [Resources]                          │
├─────────────────────────────────────────────────────────────────┤
│  Interaction Log                          [+ Log Interaction]   │
│  📞 05 May 2026  Call  "Discussed project timeline"   15 min    │
│  ☕ 20 Apr 2026  Meet  "Coffee at Starbucks SCBD"     45 min    │
│  💬 10 Apr 2026  Msg   "Checked in re: new role"               │
└─────────────────────────────────────────────────────────────────┘
```

### 3-D. Event Detail

```
┌─────────────────────────────────────────────────────────────────┐
│  🎉 Family Dinner May 2026               [Edit] [Delete]        │
│  Gathering  •  12 May 2026, 18:00–21:00  •  Rumah Bunda, Bekasi│
├─────────────────────────────────────────────────────────────────┤
│  Description: Monthly family gathering at mom's house.          │
│  Notes: Bring side dishes. Andi will bring dessert.             │
├─────────────────────────────────────────────────────────────────┤
│  Participants (5)                       [+ Add Participant]     │
│                          [Bulk Invite from Contacts]            │
├───────────────────────┬────────────┬──────────┬────────────────┤
│ Name                  │ Role       │ RSVP     │ Actions        │
├───────────────────────┼────────────┼──────────┼────────────────┤
│ Sari Rahayu           │ Host       │ Accepted │ [RSVP ▼]       │
│ Andi Vijaya           │ Attendee   │ Accepted │ [RSVP ▼]       │
│ Budi Darmawan         │ Attendee   │ Pending  │ [RSVP ▼]       │
│ Rina Nugroho          │ Attendee   │ Maybe    │ [RSVP ▼]       │
│ Tamu Eksternal        │ Guest      │ Declined │ [RSVP ▼]       │
└───────────────────────┴────────────┴──────────┴────────────────┘
```

---

## 4. Resource Module

### 4-A. Resource Library

```
┌─────────────────────────────────────────────────────────────────┐
│  📁 Resources                              [+ Upload]           │
│  Search: [_____________________]  Type: [all ▼]  Sort: [date ▼]│
├──────────────────────┬──────────────────────────────────────────┤
│ Categories           │  [Grid view]  [List view]                │
│ ─────────────────    ├──────────────────────────────────────────┤
│ 📁 Work (34)         │  ┌────────┐ ┌────────┐ ┌────────┐       │
│   📁 Projects (20)   │  │  🖼    │ │  📄    │ │  🎥    │       │
│   📁 Reports  (14)   │  │Photo1  │ │Report.p│ │Clip.mp4│       │
│ 📁 Personal (28)     │  │ 2.1 MB │ │ 890 KB │ │ 45 MB  │       │
│   📁 Travel  (15)    │  │private │ │shared  │ │private │       │
│   📁 Family  (13)    │  └────────┘ └────────┘ └────────┘       │
│ 📁 Finance  (12)     │  ┌────────┐ ┌────────┐ ┌────────┐       │
│                      │  │  🎵    │ │  📊    │ │  📄    │       │
│ [+ New Category]     │  │Song.mp3│ │Data.xl │ │Notes.d │       │
│                      │  │  8 MB  │ │ 1.2 MB │ │ 340 KB │       │
│ Visibility:          │  │public  │ │private │ │shared  │       │
│  [All|Mine|Shared]   │  └────────┘ └────────┘ └────────┘       │
└──────────────────────┴──────────────────────────────────────────┘
```

### 4-B. Upload / New Resource

```
┌─────────────────────────────────────────────────────────────────┐
│  Upload Resource                                         [✕]    │
├─────────────────────────────────────────────────────────────────┤
│  ┌─────────────────────────────────────────────────────────┐   │
│  │                                                         │   │
│  │          📎  Drop files here or click to upload         │   │
│  │                  (max 100MB per file)                   │   │
│  └─────────────────────────────────────────────────────────┘   │
│                                                                 │
│  Name:        [______________________________________]          │
│  Category:    [Work › Projects                      ▼]         │
│  Visibility:  ( ) Private  ( ) Public  (•) Shared              │
│  Description: [______________________________________]          │
│  Notes:       [______________________________________]          │
│  External URL:[______________________________________]          │
│                                                                 │
│  Tag to:  [Contact ▼] [________________]  [+ Add tag]          │
│           Tags: [Andi Vijaya ✕] [Family Dinner ✕]              │
│                                                                 │
│                    [Cancel]      [Upload & Save]                │
└─────────────────────────────────────────────────────────────────┘
```

### 4-C. Resource Detail

```
┌─────────────────────────────────────────────────────────────────┐
│  📄 Q1_Report_2026.pdf                      [Edit] [Download]   │
├──────────────────────────┬──────────────────────────────────────┤
│                          │  Type:       Document (PDF)          │
│   [PDF Preview / Icon]   │  Size:       890 KB                  │
│                          │  Uploaded:   03 May 2026             │
│                          │  Category:   Work › Reports          │
│                          │  Visibility: 🔒 Shared               │
│                          │  Downloads:  7                       │
│                          │  Views:      23                      │
├──────────────────────────┴──────────────────────────────────────┤
│  [Permissions]  [Tags]  [Share Links]                           │
├─────────────────────────────────────────────────────────────────┤
│  Tags                                          [+ Add Tag]      │
│  👤 Andi Vijaya (Contact)   🗓 Q1 Review (Event)               │
│                                                                 │
│  Shared With                                [+ Add Permission]  │
│  Budi Darmawan    viewer    no expiry    [change ▼]  [revoke]   │
│  Rina Nugroho     editor    exp 30 Jun   [change ▼]  [revoke]   │
└─────────────────────────────────────────────────────────────────┘
```

### 4-D. Share Link Manager

```
┌─────────────────────────────────────────────────────────────────┐
│  Share Links — Q1_Report_2026.pdf          [+ Create Link]      │
├───────────────────────┬──────────┬──────────┬────────┬─────────┤
│ Label                 │ Expires  │ Accessed │  PWD   │ Actions │
├───────────────────────┼──────────┼──────────┼────────┼─────────┤
│ Shared with client    │ 30 Jun   │  4 times │  No    │[Copy][✕]│
│ Board presentation    │ Never    │  3 times │  Yes   │[Copy][✕]│
└───────────────────────┴──────────┴──────────┴────────┴─────────┘

  ┌──────────────────────────────────────────────────────────┐
  │  Create New Share Link                             [✕]   │
  │  Label:    [___________________________________]         │
  │  Expires:  [2026-06-30]  or  [ ] Never expire            │
  │  Max uses: [___]         or  [ ] Unlimited               │
  │  Password: [ ] Protect with password                     │
  │                  [Cancel]   [Create Link]                │
  └──────────────────────────────────────────────────────────┘
```

### 4-E. Category Tree Manager

```
┌─────────────────────────────────────────────────────────────────┐
│  Manage Categories                         [+ Root Category]    │
├─────────────────────────────────────────────────────────────────┤
│  📁 Work                          34 items  [Edit] [Delete]     │
│    📁 Projects                    20 items  [Edit] [Delete]     │
│    📁 Reports                     14 items  [Edit] [Delete]     │
│    [+ Sub-category]                                             │
│                                                                 │
│  📁 Personal                      28 items  [Edit] [Delete]     │
│    📁 Travel                      15 items  [Edit] [Delete]     │
│    📁 Family                      13 items  [Edit] [Delete]     │
│    [+ Sub-category]                                             │
│                                                                 │
│  📁 Finance                       12 items  [Edit] [Delete]     │
│    [+ Sub-category]                                             │
└─────────────────────────────────────────────────────────────────┘
```
