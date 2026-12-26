import 'dart:convert';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:share_plus/share_plus.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const AKElectricalWorksApp());
}

const Color orange = Color(0xFFFF8A00);
const Color dark = Color(0xFF111111);
const String defaultOwnerPin = '122026';
const String defaultStaffPin = '1234';
const String ownerPinStorageKey = 'ak_owner_pin_v1';
const String staffPinStorageKey = 'ak_staff_pin_v1';
const String productsStorageKey = 'ak_products_v1';
const String transactionsStorageKey = 'ak_transactions_v1';
const String warrantiesStorageKey = 'ak_warranties_v1';
const String seedImportStorageKey = 'ak_seed_import_v1';
const String seedProductsJson = r'''[{"id":"frame-mi-7a","name":"7a","model":"MI","category":"FRAME","price":0.0,"stock":4},{"id":"frame-mi-a1-old","name":"A1 Old","model":"MI","category":"FRAME","price":0.0,"stock":1},{"id":"frame-mi-4x","name":"4X","model":"MI","category":"FRAME","price":0.0,"stock":2},{"id":"frame-mi-note-12-4g","name":"Note 12 4g","model":"MI","category":"FRAME","price":0.0,"stock":1},{"id":"frame-mi-note-12-5g","name":"Note 12 5g","model":"MI","category":"FRAME","price":0.0,"stock":2},{"id":"frame-mi-14c","name":"14C","model":"MI","category":"FRAME","price":0.0,"stock":3},{"id":"frame-mi-12c","name":"12C","model":"MI","category":"FRAME","price":0.0,"stock":2},{"id":"frame-mi-a2","name":"A2","model":"MI","category":"FRAME","price":0.0,"stock":1},{"id":"frame-mi-15-5g","name":"15 5G","model":"MI","category":"FRAME","price":0.0,"stock":1},{"id":"frame-mi-15a","name":"15A","model":"MI","category":"FRAME","price":0.0,"stock":1},{"id":"frame-mi-9a","name":"9A","model":"MI","category":"FRAME","price":0.0,"stock":1},{"id":"frame-mi-mi-10","name":"Mi 10","model":"MI","category":"FRAME","price":0.0,"stock":1},{"id":"frame-mi-mi-5","name":"Mi 5","model":"MI","category":"FRAME","price":0.0,"stock":3},{"id":"frame-mi-mi-6","name":"Mi 6","model":"MI","category":"FRAME","price":0.0,"stock":1},{"id":"frame-mi-mi-6-pro","name":"Mi 6 Pro","model":"MI","category":"FRAME","price":0.0,"stock":2},{"id":"frame-mi-y2","name":"Y2","model":"MI","category":"FRAME","price":0.0,"stock":6},{"id":"frame-mi-8a","name":"8A","model":"MI","category":"FRAME","price":0.0,"stock":5},{"id":"frame-mi-a2-old","name":"A2 Old","model":"MI","category":"FRAME","price":0.0,"stock":1},{"id":"frame-mi-c3","name":"C3","model":"MI","category":"FRAME","price":0.0,"stock":1},{"id":"frame-mi-mi-9","name":"Mi 9","model":"MI","category":"FRAME","price":0.0,"stock":1},{"id":"frame-mi-mi-9-prime","name":"Mi 9 Prime","model":"MI","category":"FRAME","price":0.0,"stock":5},{"id":"frame-mi-10-prime","name":"10 Prime","model":"MI","category":"FRAME","price":0.0,"stock":2},{"id":"frame-mi-9-power","name":"9 Power","model":"MI","category":"FRAME","price":0.0,"stock":1},{"id":"frame-mi-note-10-5g","name":"Note 10 5g","model":"MI","category":"FRAME","price":0.0,"stock":2},{"id":"frame-mi-note-10-s","name":"Note 10 S","model":"MI","category":"FRAME","price":0.0,"stock":2},{"id":"frame-mi-note-7","name":"Note 7","model":"MI","category":"FRAME","price":0.0,"stock":4},{"id":"frame-mi-note-11-5g","name":"Note 11 5g","model":"MI","category":"FRAME","price":0.0,"stock":1},{"id":"frame-mi-mi-12-5g","name":"Mi 12 5g","model":"MI","category":"FRAME","price":0.0,"stock":1},{"id":"frame-mi-note-5-pro","name":"Note 5 pro","model":"MI","category":"FRAME","price":0.0,"stock":1},{"id":"frame-mi-note-8","name":"Note 8","model":"MI","category":"FRAME","price":0.0,"stock":1},{"id":"frame-mi-mi-9-mi-9a","name":"Mi 9/Mi 9A","model":"MI","category":"FRAME","price":0.0,"stock":1},{"id":"frame-mi-mi-13-5g","name":"Mi 13 5g","model":"MI","category":"FRAME","price":0.0,"stock":1},{"id":"frame-mi-mi-13-4g","name":"Mi 13 4g","model":"MI","category":"FRAME","price":0.0,"stock":2},{"id":"frame-mi-a4-14c","name":"A4/14c","model":"MI","category":"FRAME","price":0.0,"stock":1},{"id":"frame-mi-mi-15","name":"Mi 15","model":"MI","category":"FRAME","price":0.0,"stock":1},{"id":"frame-mi-125g","name":"125g","model":"MI","category":"FRAME","price":0.0,"stock":2},{"id":"frame-mi-a-5g","name":"A 5g","model":"MI","category":"FRAME","price":0.0,"stock":2},{"id":"frame-mi-a3-new","name":"A3 New","model":"MI","category":"FRAME","price":0.0,"stock":3},{"id":"frame-vivo-y58","name":"Y58","model":"Vivo","category":"FRAME","price":0.0,"stock":2},{"id":"frame-vivo-y29","name":"Y29","model":"Vivo","category":"FRAME","price":0.0,"stock":4},{"id":"frame-vivo-iq0025","name":"IQ0025","model":"Vivo","category":"FRAME","price":0.0,"stock":2},{"id":"frame-vivo-v29e","name":"V29E","model":"Vivo","category":"FRAME","price":0.0,"stock":1},{"id":"frame-vivo-y28","name":"Y28","model":"Vivo","category":"FRAME","price":0.0,"stock":5},{"id":"frame-vivo-y27","name":"Y27","model":"Vivo","category":"FRAME","price":0.0,"stock":1},{"id":"frame-vivo-y71","name":"Y71","model":"Vivo","category":"FRAME","price":0.0,"stock":1},{"id":"frame-vivo-s1-pro","name":"S1 Pro","model":"Vivo","category":"FRAME","price":0.0,"stock":1},{"id":"frame-vivo-y75-5g","name":"Y75 5g","model":"Vivo","category":"FRAME","price":0.0,"stock":1},{"id":"frame-vivo-v21","name":"V21","model":"Vivo","category":"FRAME","price":0.0,"stock":1},{"id":"frame-vivo-y20","name":"Y20","model":"Vivo","category":"FRAME","price":0.0,"stock":2},{"id":"frame-vivo-t1","name":"T1","model":"Vivo","category":"FRAME","price":0.0,"stock":1},{"id":"frame-vivo-y29-5g","name":"Y29 5g","model":"Vivo","category":"FRAME","price":0.0,"stock":1},{"id":"frame-vivo-y100","name":"Y100","model":"Vivo","category":"FRAME","price":0.0,"stock":3},{"id":"frame-vivo-y200-y300-t3x","name":"Y200/Y300/T3X","model":"Vivo","category":"FRAME","price":0.0,"stock":6},{"id":"frame-vivo-t4x2","name":"T4X2","model":"Vivo","category":"FRAME","price":0.0,"stock":2},{"id":"frame-vivo-t1-5g","name":"T1 5g","model":"Vivo","category":"FRAME","price":0.0,"stock":1},{"id":"frame-vivo-y21","name":"Y21","model":"Vivo","category":"FRAME","price":0.0,"stock":6},{"id":"frame-vivo-y22","name":"Y22","model":"Vivo","category":"FRAME","price":0.0,"stock":4},{"id":"frame-vivo-y77","name":"Y77","model":"Vivo","category":"FRAME","price":0.0,"stock":2},{"id":"frame-vivo-y15s","name":"Y15S","model":"Vivo","category":"FRAME","price":0.0,"stock":2},{"id":"frame-vivo-y12","name":"Y12","model":"Vivo","category":"FRAME","price":0.0,"stock":6},{"id":"frame-vivo-y83","name":"Y83","model":"Vivo","category":"FRAME","price":0.0,"stock":5},{"id":"frame-vivo-y91","name":"Y91","model":"Vivo","category":"FRAME","price":0.0,"stock":2},{"id":"frame-vivo-y93","name":"Y93","model":"Vivo","category":"FRAME","price":0.0,"stock":1},{"id":"frame-vivo-y04-19e","name":"Y04/19E","model":"Vivo","category":"FRAME","price":0.0,"stock":2},{"id":"frame-vivo-v5-y69","name":"V5/Y69","model":"Vivo","category":"FRAME","price":0.0,"stock":3},{"id":"frame-vivo-y55-y53","name":"Y55/Y53","model":"Vivo","category":"FRAME","price":0.0,"stock":2},{"id":"frame-vivo-y11-5g","name":"Y11 5g","model":"Vivo","category":"FRAME","price":0.0,"stock":1},{"id":"frame-vivo-y21-5g","name":"Y21 5g","model":"Vivo","category":"FRAME","price":0.0,"stock":1},{"id":"frame-vivo-y19-5g","name":"Y19 5g","model":"Vivo","category":"FRAME","price":0.0,"stock":1},{"id":"frame-vivo-y31-5g","name":"Y31 5g","model":"Vivo","category":"FRAME","price":0.0,"stock":1},{"id":"frame-vivo-y51-pro","name":"Y51 Pro","model":"Vivo","category":"FRAME","price":0.0,"stock":1},{"id":"frame-vivo-v9","name":"V9","model":"Vivo","category":"FRAME","price":0.0,"stock":1},{"id":"frame-vivo-mi-14c","name":"mi 14c","model":"Vivo","category":"FRAME","price":0.0,"stock":1},{"id":"frame-vivo-mi-13","name":"mi 13","model":"Vivo","category":"FRAME","price":0.0,"stock":3},{"id":"frame-vivo-mi-15","name":"mi 15","model":"Vivo","category":"FRAME","price":0.0,"stock":1},{"id":"frame-vivo-ml-5g","name":"ml 5g","model":"Vivo","category":"FRAME","price":0.0,"stock":1},{"id":"frame-oppo-a5-2020","name":"A5 2020","model":"Oppo","category":"FRAME","price":0.0,"stock":1},{"id":"frame-oppo-a9","name":"A9","model":"Oppo","category":"FRAME","price":0.0,"stock":1},{"id":"frame-oppo-a77","name":"A77","model":"Oppo","category":"FRAME","price":0.0,"stock":1},{"id":"frame-oppo-a18-a38","name":"A18/A38","model":"Oppo","category":"FRAME","price":0.0,"stock":5},{"id":"frame-oppo-a17k","name":"A17k","model":"Oppo","category":"FRAME","price":0.0,"stock":2},{"id":"frame-oppo-f25-pro-4g","name":"f25 pro 4g","model":"Oppo","category":"FRAME","price":0.0,"stock":1},{"id":"frame-oppo-a76","name":"A76","model":"Oppo","category":"FRAME","price":0.0,"stock":1},{"id":"frame-oppo-a37","name":"A37","model":"Oppo","category":"FRAME","price":0.0,"stock":2},{"id":"frame-oppo-a15","name":"A15","model":"Oppo","category":"FRAME","price":0.0,"stock":2},{"id":"frame-oppo-a57-old","name":"A57 Old","model":"Oppo","category":"FRAME","price":0.0,"stock":2},{"id":"frame-oppo-a83","name":"A83","model":"Oppo","category":"FRAME","price":0.0,"stock":2},{"id":"frame-oppo-a6x-5g","name":"A6X 5G","model":"Oppo","category":"FRAME","price":0.0,"stock":2},{"id":"frame-oppo-a5x-k13","name":"A5X / K13","model":"Oppo","category":"FRAME","price":0.0,"stock":2},{"id":"frame-oppo-f25s-pro","name":"f25s pro","model":"Oppo","category":"FRAME","price":0.0,"stock":4},{"id":"frame-oppo-a57-5g","name":"A57 5g","model":"Oppo","category":"FRAME","price":0.0,"stock":5},{"id":"frame-oppo-a55-5g","name":"A55 5g","model":"Oppo","category":"FRAME","price":0.0,"stock":4},{"id":"frame-oppo-a53-54","name":"A53/54","model":"Oppo","category":"FRAME","price":0.0,"stock":2},{"id":"frame-oppo-a31","name":"A31","model":"Oppo","category":"FRAME","price":0.0,"stock":2},{"id":"frame-oppo-a31-2020","name":"A31 2020","model":"Oppo","category":"FRAME","price":0.0,"stock":1},{"id":"frame-oppo-a79","name":"A79","model":"Oppo","category":"FRAME","price":0.0,"stock":3},{"id":"frame-oppo-a93","name":"A93","model":"Oppo","category":"FRAME","price":0.0,"stock":2},{"id":"frame-oppo-k10","name":"K10","model":"Oppo","category":"FRAME","price":0.0,"stock":2},{"id":"frame-oppo-a74","name":"A74","model":"Oppo","category":"FRAME","price":0.0,"stock":3},{"id":"frame-oppo-a58","name":"A58","model":"Oppo","category":"FRAME","price":0.0,"stock":1},{"id":"frame-oppo-f17","name":"F17","model":"Oppo","category":"FRAME","price":0.0,"stock":1},{"id":"frame-oppo-a17-pro","name":"A17 PRO","model":"Oppo","category":"FRAME","price":0.0,"stock":1},{"id":"frame-oppo-f21-4g","name":"F21 4g","model":"Oppo","category":"FRAME","price":0.0,"stock":1},{"id":"frame-oppo-f21-5g","name":"F21 5g","model":"Oppo","category":"FRAME","price":0.0,"stock":1},{"id":"frame-oppo-f9","name":"F9","model":"Oppo","category":"FRAME","price":0.0,"stock":2},{"id":"frame-oppo-f3","name":"F3","model":"Oppo","category":"FRAME","price":0.0,"stock":2},{"id":"frame-oppo-f5","name":"F5","model":"Oppo","category":"FRAME","price":0.0,"stock":2},{"id":"frame-oppo-f1s","name":"F1S","model":"Oppo","category":"FRAME","price":0.0,"stock":2},{"id":"frame-oppo-f7","name":"F7","model":"Oppo","category":"FRAME","price":0.0,"stock":2},{"id":"frame-oppo-a52","name":"A52","model":"Oppo","category":"FRAME","price":0.0,"stock":1},{"id":"frame-oppo-f1-plus","name":"F1 Plus","model":"Oppo","category":"FRAME","price":0.0,"stock":1},{"id":"frame-oppo-a1k","name":"A1K","model":"Oppo","category":"FRAME","price":0.0,"stock":5},{"id":"frame-oppo-k10-5g","name":"K10 5g","model":"Oppo","category":"FRAME","price":0.0,"stock":2},{"id":"frame-oppo-a3x-4g","name":"A3X 4g","model":"Oppo","category":"FRAME","price":0.0,"stock":1},{"id":"frame-oppo-k3","name":"K3","model":"Oppo","category":"FRAME","price":0.0,"stock":2},{"id":"frame-oppo-a3-pro-k12x","name":"A3 Pro/K12X","model":"Oppo","category":"FRAME","price":0.0,"stock":2},{"id":"frame-oppo-a3x","name":"A3X","model":"Oppo","category":"FRAME","price":0.0,"stock":1},{"id":"frame-oppo-f23","name":"F23","model":"Oppo","category":"FRAME","price":0.0,"stock":2},{"id":"frame-oppo-a98","name":"A98","model":"Oppo","category":"FRAME","price":0.0,"stock":1},{"id":"frame-oppo-f21-pro-4g","name":"F21-PRO  4g","model":"Oppo","category":"FRAME","price":0.0,"stock":2},{"id":"frame-oppo-a17","name":"A17","model":"Oppo","category":"FRAME","price":0.0,"stock":2},{"id":"frame-realme-narzo-10","name":"Narzo 10","model":"Realme","category":"FRAME","price":0.0,"stock":2},{"id":"frame-realme-narzo-10a","name":"Narzo 10A","model":"Realme","category":"FRAME","price":0.0,"stock":2},{"id":"frame-realme-narzo-20","name":"Narzo 20","model":"Realme","category":"FRAME","price":0.0,"stock":2},{"id":"frame-realme-narzo-20a","name":"Narzo 20A","model":"Realme","category":"FRAME","price":0.0,"stock":3},{"id":"frame-realme-narzo-20-pro","name":"Narzo 20 Pro","model":"Realme","category":"FRAME","price":0.0,"stock":2},{"id":"frame-realme-narzo-30a","name":"Narzo 30A","model":"Realme","category":"FRAME","price":0.0,"stock":2},{"id":"frame-realme-realme-6","name":"Realme 6","model":"Realme","category":"FRAME","price":0.0,"stock":1},{"id":"frame-realme-narzo-50","name":"Narzo 50","model":"Realme","category":"FRAME","price":0.0,"stock":2},{"id":"frame-realme-narzo-30","name":"Narzo 30","model":"Realme","category":"FRAME","price":0.0,"stock":2},{"id":"frame-realme-narzo-30-pro","name":"Narzo 30 Pro","model":"Realme","category":"FRAME","price":0.0,"stock":2},{"id":"frame-realme-realme11","name":"Realme11","model":"Realme","category":"FRAME","price":0.0,"stock":1},{"id":"frame-realme-realme-9i-5g","name":"Realme 9i 5g","model":"Realme","category":"FRAME","price":0.0,"stock":1},{"id":"frame-realme-narzo-50a","name":"Narzo 50A","model":"Realme","category":"FRAME","price":0.0,"stock":1},{"id":"frame-realme-c85","name":"C85","model":"Realme","category":"FRAME","price":0.0,"stock":1},{"id":"frame-realme-c83","name":"C83","model":"Realme","category":"FRAME","price":0.0,"stock":1},{"id":"frame-realme-realme-2-pro","name":"Realme 2 Pro","model":"Realme","category":"FRAME","price":0.0,"stock":1},{"id":"frame-realme-realme-2","name":"Realme 2","model":"Realme","category":"FRAME","price":0.0,"stock":2},{"id":"frame-realme-realme-3","name":"Realme 3","model":"Realme","category":"FRAME","price":0.0,"stock":2},{"id":"frame-realme-realme-3-pro","name":"Realme 3 pro","model":"Realme","category":"FRAME","price":0.0,"stock":1},{"id":"frame-realme-realme-11x-5g","name":"Realme 11X 5g","model":"Realme","category":"FRAME","price":0.0,"stock":2},{"id":"frame-realme-realme-6-pro-5g","name":"Realme 6 Pro 5g","model":"Realme","category":"FRAME","price":0.0,"stock":2},{"id":"frame-realme-15t","name":"15T","model":"Realme","category":"FRAME","price":0.0,"stock":1},{"id":"frame-realme-realme-6i","name":"Realme 6i","model":"Realme","category":"FRAME","price":0.0,"stock":1},{"id":"frame-realme-realme-7","name":"Realme 7","model":"Realme","category":"FRAME","price":0.0,"stock":1},{"id":"frame-realme-realme-8-4g","name":"Realme 8 4g","model":"Realme","category":"FRAME","price":0.0,"stock":1},{"id":"frame-realme-realme-5","name":"Realme 5","model":"Realme","category":"FRAME","price":0.0,"stock":2},{"id":"frame-realme-realme-5-pro","name":"Realme 5 Pro","model":"Realme","category":"FRAME","price":0.0,"stock":2},{"id":"frame-realme-realme-5i","name":"Realme 5i","model":"Realme","category":"FRAME","price":0.0,"stock":2},{"id":"frame-realme-realme-1","name":"Realme 1","model":"Realme","category":"FRAME","price":0.0,"stock":3},{"id":"frame-realme-14x","name":"14X","model":"Realme","category":"FRAME","price":0.0,"stock":1},{"id":"frame-realme-realme-c61","name":"Realme C61","model":"Realme","category":"FRAME","price":0.0,"stock":1},{"id":"frame-realme-realme-4","name":"Realme 4","model":"Realme","category":"FRAME","price":0.0,"stock":1},{"id":"frame-realme-c15","name":"C15","model":"Realme","category":"FRAME","price":0.0,"stock":1},{"id":"frame-realme-c3","name":"C3","model":"Realme","category":"FRAME","price":0.0,"stock":1},{"id":"frame-realme-c21","name":"C21","model":"Realme","category":"FRAME","price":0.0,"stock":1},{"id":"frame-realme-c12","name":"C12","model":"Realme","category":"FRAME","price":0.0,"stock":1},{"id":"frame-realme-c11","name":"C11","model":"Realme","category":"FRAME","price":0.0,"stock":1},{"id":"frame-realme-c71","name":"C71","model":"Realme","category":"FRAME","price":0.0,"stock":2},{"id":"frame-realme-realme-c63","name":"Realme C63","model":"Realme","category":"FRAME","price":0.0,"stock":2},{"id":"frame-realme-realme-12-5g","name":"Realme 12 5g","model":"Realme","category":"FRAME","price":0.0,"stock":1},{"id":"frame-realme-c31","name":"C31","model":"Realme","category":"FRAME","price":0.0,"stock":2},{"id":"frame-realme-c67","name":"C67","model":"Realme","category":"FRAME","price":0.0,"stock":2},{"id":"frame-realme-c35","name":"C35","model":"Realme","category":"FRAME","price":0.0,"stock":4},{"id":"frame-realme-realme-c31","name":"realme c31","model":"Realme","category":"FRAME","price":0.0,"stock":2},{"id":"frame-realme-realme-c33","name":"realme c33","model":"Realme","category":"FRAME","price":0.0,"stock":2},{"id":"frame-samsung-a31","name":"A31","model":"Samsung","category":"FRAME","price":0.0,"stock":1},{"id":"frame-samsung-a03s","name":"A03S","model":"Samsung","category":"FRAME","price":0.0,"stock":2},{"id":"frame-samsung-a02s","name":"A02S","model":"Samsung","category":"FRAME","price":0.0,"stock":1},{"id":"frame-samsung-a04","name":"A04","model":"Samsung","category":"FRAME","price":0.0,"stock":1},{"id":"frame-samsung-a06-5g","name":"A06 5g","model":"Samsung","category":"FRAME","price":0.0,"stock":1},{"id":"frame-samsung-a12","name":"A12","model":"Samsung","category":"FRAME","price":0.0,"stock":1},{"id":"frame-samsung-a13-4g","name":"A13 4g","model":"Samsung","category":"FRAME","price":0.0,"stock":1},{"id":"frame-samsung-a16","name":"A16","model":"Samsung","category":"FRAME","price":0.0,"stock":1},{"id":"frame-samsung-a01","name":"A01","model":"Samsung","category":"FRAME","price":0.0,"stock":1},{"id":"frame-samsung-a10","name":"A10","model":"Samsung","category":"FRAME","price":0.0,"stock":1},{"id":"frame-samsung-a21s","name":"A21S","model":"Samsung","category":"FRAME","price":0.0,"stock":2},{"id":"frame-samsung-a22-5g","name":"A22 5g","model":"Samsung","category":"FRAME","price":0.0,"stock":1},{"id":"frame-samsung-a14-5g","name":"A14 5g","model":"Samsung","category":"FRAME","price":0.0,"stock":2},{"id":"frame-samsung-a15","name":"A15","model":"Samsung","category":"FRAME","price":0.0,"stock":1},{"id":"frame-samsung-a07","name":"A07","model":"Samsung","category":"FRAME","price":0.0,"stock":2},{"id":"frame-samsung-a70","name":"A70","model":"Samsung","category":"FRAME","price":0.0,"stock":1},{"id":"frame-samsung-a30","name":"A30","model":"Samsung","category":"FRAME","price":0.0,"stock":2},{"id":"frame-samsung-m13","name":"M13","model":"Samsung","category":"FRAME","price":0.0,"stock":1},{"id":"frame-samsung-a33","name":"A33","model":"Samsung","category":"FRAME","price":0.0,"stock":1},{"id":"frame-samsung-a03-core","name":"A03 Core","model":"Samsung","category":"FRAME","price":0.0,"stock":2},{"id":"frame-samsung-m15","name":"m15","model":"Samsung","category":"FRAME","price":0.0,"stock":2},{"id":"frame-techno-infix-spark-8","name":"Spark 8","model":"Techno Infix","category":"FRAME","price":0.0,"stock":4},{"id":"frame-techno-infix-spark-go-2021-ke5","name":"Spark go 2021(KE5)","model":"Techno Infix","category":"FRAME","price":0.0,"stock":4},{"id":"frame-techno-infix-kg6k","name":"KG6K","model":"Techno Infix","category":"FRAME","price":0.0,"stock":3},{"id":"frame-techno-infix-spark-8t-kg6p","name":"Spark 8T (KG6P)","model":"Techno Infix","category":"FRAME","price":0.0,"stock":3},{"id":"frame-techno-infix-bb4k","name":"BB4K","model":"Techno Infix","category":"FRAME","price":0.0,"stock":2},{"id":"frame-techno-infix-spark-7-pro-kf8","name":"Spark 7 Pro (KF8)","model":"Techno Infix","category":"FRAME","price":0.0,"stock":4},{"id":"frame-techno-infix-kg8","name":"KG8","model":"Techno Infix","category":"FRAME","price":0.0,"stock":2},{"id":"frame-techno-infix-camon-20-pro-ck7n","name":"CAMON 20 Pro (ck7n)","model":"Techno Infix","category":"FRAME","price":0.0,"stock":2},{"id":"frame-techno-infix-spark-7-kf6p","name":"SPARK 7 (KF6P)","model":"Techno Infix","category":"FRAME","price":0.0,"stock":2},{"id":"frame-techno-infix-pova-neo-le8","name":"POVA NEO (LE8)","model":"Techno Infix","category":"FRAME","price":0.0,"stock":2},{"id":"frame-techno-infix-ke6","name":"KE6","model":"Techno Infix","category":"FRAME","price":0.0,"stock":1},{"id":"frame-techno-infix-bf7","name":"BF7","model":"Techno Infix","category":"FRAME","price":0.0,"stock":1},{"id":"frame-techno-infix-camon-sky-2-l6502","name":"CAMON SKY 2 (L6502)","model":"Techno Infix","category":"FRAME","price":0.0,"stock":1},{"id":"frame-techno-infix-camon-15-cd7","name":"CAMON 15 (CD7)","model":"Techno Infix","category":"FRAME","price":0.0,"stock":1},{"id":"frame-techno-infix-kf6","name":"KF6","model":"Techno Infix","category":"FRAME","price":0.0,"stock":5},{"id":"frame-techno-infix-kd6","name":"KD6","model":"Techno Infix","category":"FRAME","price":0.0,"stock":2},{"id":"frame-techno-infix-ke5","name":"KE5","model":"Techno Infix","category":"FRAME","price":0.0,"stock":1},{"id":"frame-tecno-x6811-x6815","name":"X6815","model":"TECNO X6811","category":"FRAME","price":0.0,"stock":4},{"id":"frame-tecno-x6811-x6816","name":"X6816","model":"TECNO X6811","category":"FRAME","price":0.0,"stock":4},{"id":"frame-tecno-x6811-x6812","name":"x6812","model":"TECNO X6811","category":"FRAME","price":0.0,"stock":4},{"id":"frame-tecno-x6811-x6819","name":"X6819","model":"TECNO X6811","category":"FRAME","price":0.0,"stock":4},{"id":"frame-tecno-x6811-x6817","name":"X6817","model":"TECNO X6811","category":"FRAME","price":0.0,"stock":4},{"id":"frame-tecno-x6811-x6525","name":"x6525","model":"TECNO X6811","category":"FRAME","price":0.0,"stock":2},{"id":"frame-tecno-x6811-kg5","name":"kg5","model":"TECNO X6811","category":"FRAME","price":0.0,"stock":1},{"id":"frame-tecno-x6811-x6820","name":"X6820","model":"TECNO X6811","category":"FRAME","price":0.0,"stock":4},{"id":"frame-tecno-x6811-x6823","name":"X6823","model":"TECNO X6811","category":"FRAME","price":0.0,"stock":2},{"id":"frame-tecno-x6811-x6825","name":"X6825","model":"TECNO X6811","category":"FRAME","price":0.0,"stock":1},{"id":"frame-tecno-x65xx-x6515-smart-7-hd","name":"X6515 (SMART 7 HD)","model":"TECNO X65XX","category":"FRAME","price":0.0,"stock":3},{"id":"frame-tecno-x65xx-x6517","name":"X6517","model":"TECNO X65XX","category":"FRAME","price":0.0,"stock":1},{"id":"frame-tecno-x65xx-x6511","name":"X6511","model":"TECNO X65XX","category":"FRAME","price":0.0,"stock":3},{"id":"frame-tecno-x65xx-x6516","name":"X6516","model":"TECNO X65XX","category":"FRAME","price":0.0,"stock":2},{"id":"frame-tecno-x65xx-bf7","name":"bf7:","model":"TECNO X65XX","category":"FRAME","price":0.0,"stock":2},{"id":"frame-tecno-x67xx-x6711","name":"X6711","model":"TECNO X67XX","category":"FRAME","price":0.0,"stock":4},{"id":"frame-tecno-x65x-x659-le6-hot-10","name":"X659(LE6) HOT 10","model":"TECNO X65X","category":"FRAME","price":0.0,"stock":2},{"id":"frame-tecno-x65x-x655c-hot-9","name":"X655C (HOT 9)","model":"TECNO X65X","category":"FRAME","price":0.0,"stock":2},{"id":"frame-tecno-x65x-x650","name":"X650","model":"TECNO X65X","category":"FRAME","price":0.0,"stock":2},{"id":"frame-tecno-x65x-x653","name":"X653","model":"TECNO X65X","category":"FRAME","price":0.0,"stock":2},{"id":"frame-tecno-x65x-x657","name":"X657","model":"TECNO X65X","category":"FRAME","price":0.0,"stock":2},{"id":"frame-tecno-x65x-x652","name":"X652","model":"TECNO X65X","category":"FRAME","price":0.0,"stock":2},{"id":"frame-tecno-x66x-x662","name":"X662","model":"TECNO X66X","category":"FRAME","price":0.0,"stock":2},{"id":"frame-tecno-x66x-x663","name":"X663","model":"TECNO X66X","category":"FRAME","price":0.0,"stock":2},{"id":"frame-tecno-x66x-x666","name":"X666","model":"TECNO X66X","category":"FRAME","price":0.0,"stock":3},{"id":"frame-tecno-x66x-x668","name":"X668","model":"TECNO X66X","category":"FRAME","price":0.0,"stock":2},{"id":"frame-tecno-x66x-x669","name":"X669","model":"TECNO X66X","category":"FRAME","price":0.0,"stock":2},{"id":"frame-tecnon-x67x-x670","name":"X670","model":"TECNON X67X","category":"FRAME","price":0.0,"stock":2},{"id":"frame-tecnon-x67x-x671","name":"X671","model":"TECNON X67X","category":"FRAME","price":0.0,"stock":2},{"id":"frame-tecnon-x67x-x675","name":"X675","model":"TECNON X67X","category":"FRAME","price":0.0,"stock":4},{"id":"frame-tecno-x68x-x680","name":"X680","model":"TECNO X68X","category":"FRAME","price":0.0,"stock":2},{"id":"frame-tecno-x68x-x682-hot-10","name":"X682 (HOT 10)","model":"TECNO X68X","category":"FRAME","price":0.0,"stock":1},{"id":"frame-tecno-x68x-x688","name":"X688","model":"TECNO X68X","category":"FRAME","price":0.0,"stock":3},{"id":"frame-tecno-x68x-x689","name":"X689","model":"TECNO X68X","category":"FRAME","price":0.0,"stock":2},{"id":"frame-techno-x69x-x690","name":"X690","model":"Techno X69X","category":"FRAME","price":0.0,"stock":2},{"id":"frame-techno-x69x-x693","name":"X693","model":"Techno X69X","category":"FRAME","price":0.0,"stock":2},{"id":"frame-techno-x69x-x698","name":"X698","model":"Techno X69X","category":"FRAME","price":0.0,"stock":2},{"id":"back-panel-mi-poco-x3","name":"poco x3","model":"MI","category":"BACK PANEL","price":0.0,"stock":1},{"id":"back-panel-mi-mi-6","name":"mi 6","model":"MI","category":"BACK PANEL","price":0.0,"stock":3},{"id":"back-panel-mi-mi-note-7","name":"mi note 7","model":"MI","category":"BACK PANEL","price":0.0,"stock":8},{"id":"back-panel-mi-note-4","name":"note 4","model":"MI","category":"BACK PANEL","price":0.0,"stock":3},{"id":"back-panel-mi-9-power","name":"9 power","model":"MI","category":"BACK PANEL","price":0.0,"stock":2},{"id":"back-panel-mi-y2","name":"y2","model":"MI","category":"BACK PANEL","price":0.0,"stock":2},{"id":"back-panel-mi-9c","name":"9c","model":"MI","category":"BACK PANEL","price":0.0,"stock":2},{"id":"back-panel-mi-a1","name":"a1","model":"MI","category":"BACK PANEL","price":0.0,"stock":1},{"id":"back-panel-mi-mi7","name":"MI7","model":"MI","category":"BACK PANEL","price":0.0,"stock":2},{"id":"back-panel-mi-nt9","name":"NT9","model":"MI","category":"BACK PANEL","price":0.0,"stock":1},{"id":"back-panel-vivo-v5","name":"v5","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":1},{"id":"back-panel-vivo-y02","name":"y02","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":1},{"id":"back-panel-vivo-x100","name":"x100","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":1},{"id":"back-panel-vivo-y100-y200","name":"y100/y200","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":1},{"id":"back-panel-vivo-y300","name":"y300","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":1},{"id":"back-panel-vivo-v21","name":"v21","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":1},{"id":"back-panel-vivo-y28","name":"y28","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":1},{"id":"back-panel-vivo-y73","name":"y73","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":2},{"id":"back-panel-vivo-y53","name":"y53","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":1},{"id":"back-panel-vivo-y93","name":"y93","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":1},{"id":"back-panel-vivo-y15","name":"y15","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":5},{"id":"back-panel-vivo-y17","name":"y17","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":7},{"id":"back-panel-vivo-y18","name":"y18","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":8},{"id":"back-panel-vivo-y19","name":"y19","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":9},{"id":"back-panel-vivo-y23","name":"y23","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":13},{"id":"back-panel-vivo-y24","name":"y24","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":14},{"id":"back-panel-oppo-a31","name":"a31","model":"Oppo","category":"BACK PANEL","price":0.0,"stock":1},{"id":"back-panel-oppo-a76","name":"a76","model":"Oppo","category":"BACK PANEL","price":0.0,"stock":1},{"id":"back-panel-oppo-a9-2020","name":"a9 2020","model":"Oppo","category":"BACK PANEL","price":0.0,"stock":2},{"id":"back-panel-oppo-f23","name":"F23","model":"Oppo","category":"BACK PANEL","price":0.0,"stock":1},{"id":"back-panel-oppo-a12","name":"a12","model":"Oppo","category":"BACK PANEL","price":0.0,"stock":1},{"id":"back-panel-realme-ram-11-narzo-60","name":"Ram 11/Narzo 60","model":"Realme","category":"BACK PANEL","price":0.0,"stock":1},{"id":"back-panel-realme-c-53","name":"C 53","model":"Realme","category":"BACK PANEL","price":0.0,"stock":3},{"id":"back-panel-realme-realm-3","name":"Realm 3","model":"Realme","category":"BACK PANEL","price":0.0,"stock":2},{"id":"back-panel-realme-realme-1","name":"Realme 1","model":"Realme","category":"BACK PANEL","price":0.0,"stock":3},{"id":"back-panel-realme-c20","name":"c20","model":"Realme","category":"BACK PANEL","price":0.0,"stock":2},{"id":"back-panel-realme-rl-c11","name":"Rl-c11","model":"Realme","category":"BACK PANEL","price":0.0,"stock":4},{"id":"back-panel-realme-rl-p1","name":"RL-p1","model":"Realme","category":"BACK PANEL","price":0.0,"stock":1},{"id":"back-panel-realme-rl-5","name":"Rl-5","model":"Realme","category":"BACK PANEL","price":0.0,"stock":1},{"id":"back-panel-realme-realme-c63","name":"Realme C63","model":"Realme","category":"BACK PANEL","price":0.0,"stock":2},{"id":"back-panel-realme-realme-c31","name":"Realme C31","model":"Realme","category":"BACK PANEL","price":0.0,"stock":2},{"id":"back-panel-realme-realme-67","name":"Realme 67","model":"Realme","category":"BACK PANEL","price":0.0,"stock":2},{"id":"back-panel-realme-narzo-70","name":"Narzo 70","model":"Realme","category":"BACK PANEL","price":0.0,"stock":3},{"id":"back-panel-realme-narzo-150","name":"Narzo 150","model":"Realme","category":"BACK PANEL","price":0.0,"stock":4},{"id":"back-panel-realme-narzo-230","name":"Narzo 230","model":"Realme","category":"BACK PANEL","price":0.0,"stock":5},{"id":"back-panel-realme-narzo-310","name":"Narzo 310","model":"Realme","category":"BACK PANEL","price":0.0,"stock":6},{"id":"back-panel-realme-realme-c82","name":"Realme C82","model":"Realme","category":"BACK PANEL","price":0.0,"stock":7},{"id":"back-panel-realme-narzo-390","name":"Narzo 390","model":"Realme","category":"BACK PANEL","price":0.0,"stock":7},{"id":"back-panel-samsung-a04","name":"A04","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":1},{"id":"back-panel-samsung-m01","name":"M01","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":1},{"id":"back-panel-samsung-a01","name":"A01","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":1},{"id":"back-panel-samsung-a03","name":"A03","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":1},{"id":"back-panel-honor-9-lite","name":"9 lite","model":"Honor","category":"BACK PANEL","price":0.0,"stock":7},{"id":"back-panel-honor-10-lite","name":"10 lite","model":"Honor","category":"BACK PANEL","price":0.0,"stock":9},{"id":"back-panel-honor-11-lite","name":"11 lite","model":"Honor","category":"BACK PANEL","price":0.0,"stock":11},{"id":"back-panel-honor-12-lite","name":"12 lite","model":"Honor","category":"BACK PANEL","price":0.0,"stock":13},{"id":"back-panel-honor-13-lite","name":"13 lite","model":"Honor","category":"BACK PANEL","price":0.0,"stock":15},{"id":"back-panel-honor-14-lite","name":"14 lite","model":"Honor","category":"BACK PANEL","price":0.0,"stock":17},{"id":"back-panel-honor-15-lite","name":"15 lite","model":"Honor","category":"BACK PANEL","price":0.0,"stock":19},{"id":"back-panel-honor-16-lite","name":"16 lite","model":"Honor","category":"BACK PANEL","price":0.0,"stock":21},{"id":"back-panel-honor-17-lite","name":"17 lite","model":"Honor","category":"BACK PANEL","price":0.0,"stock":23},{"id":"back-panel-honor-18-lite","name":"18 lite","model":"Honor","category":"BACK PANEL","price":0.0,"stock":25},{"id":"back-panel-honor-19-lite","name":"19 lite","model":"Honor","category":"BACK PANEL","price":0.0,"stock":27},{"id":"back-panel-honor-20-lite","name":"20 lite","model":"Honor","category":"BACK PANEL","price":0.0,"stock":29},{"id":"back-panel-honor-21-lite","name":"21 lite","model":"Honor","category":"BACK PANEL","price":0.0,"stock":31},{"id":"battery-mi-bn31","name":"BN31","model":"MI","category":"BATTERY","price":0.0,"stock":6},{"id":"battery-mi-bn37","name":"BN37","model":"MI","category":"BATTERY","price":0.0,"stock":2},{"id":"battery-mi-bn30","name":"BN30","model":"MI","category":"BATTERY","price":0.0,"stock":5},{"id":"battery-mi-bn34","name":"BN34","model":"MI","category":"BATTERY","price":0.0,"stock":3},{"id":"battery-mi-bn36","name":"BN36","model":"MI","category":"BATTERY","price":0.0,"stock":1},{"id":"battery-mi-bn35","name":"BN35","model":"MI","category":"BATTERY","price":0.0,"stock":4},{"id":"battery-mi-bn43","name":"BN43","model":"MI","category":"BATTERY","price":0.0,"stock":5},{"id":"battery-mi-bn44","name":"BN44","model":"MI","category":"BATTERY","price":0.0,"stock":4},{"id":"battery-mi-bn46","name":"BN46","model":"MI","category":"BATTERY","price":0.0,"stock":4},{"id":"battery-mi-bn47","name":"BN47","model":"MI","category":"BATTERY","price":0.0,"stock":4},{"id":"battery-mi-bn48","name":"BN48","model":"MI","category":"BATTERY","price":0.0,"stock":2},{"id":"battery-mi-bn45","name":"BN45","model":"MI","category":"BATTERY","price":0.0,"stock":1},{"id":"battery-mi-bn5u","name":"BN5U","model":"MI","category":"BATTERY","price":0.0,"stock":1},{"id":"battery-mi-bn5m","name":"BN5M","model":"MI","category":"BATTERY","price":0.0,"stock":1},{"id":"battery-mi-bn51","name":"BN51","model":"MI","category":"BATTERY","price":0.0,"stock":3},{"id":"battery-mi-bn54","name":"BN54","model":"MI","category":"BATTERY","price":0.0,"stock":1},{"id":"battery-mi-bn53","name":"BN53","model":"MI","category":"BATTERY","price":0.0,"stock":3},{"id":"battery-mi-bn55","name":"BN55","model":"MI","category":"BATTERY","price":0.0,"stock":1},{"id":"battery-mi-bn52","name":"BN52","model":"MI","category":"BATTERY","price":0.0,"stock":4},{"id":"battery-mi-bn57","name":"BN57","model":"MI","category":"BATTERY","price":0.0,"stock":3},{"id":"battery-mi-bn61","name":"BN61","model":"MI","category":"BATTERY","price":0.0,"stock":3},{"id":"battery-mi-bn62","name":"BN62","model":"MI","category":"BATTERY","price":0.0,"stock":2},{"id":"battery-mi-bn63","name":"BN63","model":"MI","category":"BATTERY","price":0.0,"stock":3},{"id":"battery-mi-bn66","name":"BN66","model":"MI","category":"BATTERY","price":0.0,"stock":1},{"id":"battery-mi-bn65","name":"BN65","model":"MI","category":"BATTERY","price":0.0,"stock":1},{"id":"battery-mi-bm5a","name":"BM5A","model":"MI","category":"BATTERY","price":0.0,"stock":2},{"id":"battery-mi-bm4e","name":"BM4E","model":"MI","category":"BATTERY","price":0.0,"stock":2},{"id":"battery-mi-bm4f","name":"BM4F","model":"MI","category":"BATTERY","price":0.0,"stock":1},{"id":"battery-mi-bm4p","name":"BM4P","model":"MI","category":"BATTERY","price":0.0,"stock":1},{"id":"battery-mi-bm4y","name":"BM4Y","model":"MI","category":"BATTERY","price":0.0,"stock":1},{"id":"battery-mi-bm4w","name":"BM4W","model":"MI","category":"BATTERY","price":0.0,"stock":2},{"id":"battery-mi-bp-45","name":"Bp-45","model":"MI","category":"BATTERY","price":0.0,"stock":1},{"id":"battery-mi-bp47","name":"BP47","model":"MI","category":"BATTERY","price":0.0,"stock":1},{"id":"battery-mi-bp5e","name":"BP5E","model":"MI","category":"BATTERY","price":0.0,"stock":1},{"id":"battery-mi-ba10","name":"BA10","model":"MI","category":"BATTERY","price":0.0,"stock":1},{"id":"battery-mi-bn5a","name":"BN5A","model":"MI","category":"BATTERY","price":0.0,"stock":1},{"id":"battery-mi-bn5t","name":"BN5T","model":"MI","category":"BATTERY","price":0.0,"stock":2},{"id":"battery-mi-bn5k","name":"BN5K","model":"MI","category":"BATTERY","price":0.0,"stock":1},{"id":"battery-mi-bn5d","name":"BN5D","model":"MI","category":"BATTERY","price":0.0,"stock":1},{"id":"battery-mi-bn5f","name":"BN5F","model":"MI","category":"BATTERY","price":0.0,"stock":1},{"id":"battery-mi-bn5e","name":"BN5E","model":"MI","category":"BATTERY","price":0.0,"stock":1},{"id":"battery-mi-bn5c","name":"BN5C","model":"MI","category":"BATTERY","price":0.0,"stock":1},{"id":"battery-mi-bn5x","name":"BN5X","model":"MI","category":"BATTERY","price":0.0,"stock":3},{"id":"battery-mi-bb16","name":"BB16","model":"MI","category":"BATTERY","price":0.0,"stock":2},{"id":"battery-mi-bn8","name":"BN8","model":"MI","category":"BATTERY","price":0.0,"stock":3},{"id":"battery-mi-bn3a","name":"BN3A","model":"MI","category":"BATTERY","price":0.0,"stock":1},{"id":"battery-mi-bt7","name":"BT7","model":"MI","category":"BATTERY","price":0.0,"stock":1},{"id":"battery-mi-ba45","name":"BA45","model":"MI","category":"BATTERY","price":0.0,"stock":1},{"id":"battery-mi-bm4j","name":"BM4J","model":"MI","category":"BATTERY","price":0.0,"stock":3},{"id":"battery-mi-bm3","name":"BM3","model":"MI","category":"BATTERY","price":0.0,"stock":1},{"id":"battery-vivo-bw0","name":"BW0","model":"Vivo","category":"BATTERY","price":0.0,"stock":2},{"id":"battery-vivo-bw1","name":"BW1","model":"Vivo","category":"BATTERY","price":0.0,"stock":2},{"id":"battery-vivo-bw3","name":"BW3","model":"Vivo","category":"BATTERY","price":0.0,"stock":2},{"id":"battery-vivo-bo5","name":"BO5","model":"Vivo","category":"BATTERY","price":0.0,"stock":2},{"id":"battery-vivo-bo8","name":"BO8","model":"Vivo","category":"BATTERY","price":0.0,"stock":2},{"id":"battery-vivo-bg2","name":"BG2","model":"Vivo","category":"BATTERY","price":0.0,"stock":1},{"id":"battery-vivo-bg7","name":"BG7","model":"Vivo","category":"BATTERY","price":0.0,"stock":4},{"id":"battery-vivo-bh9","name":"BH9","model":"Vivo","category":"BATTERY","price":0.0,"stock":2},{"id":"battery-vivo-bh0","name":"BH0","model":"Vivo","category":"BATTERY","price":0.0,"stock":1},{"id":"battery-vivo-bf3","name":"BF3","model":"Vivo","category":"BATTERY","price":0.0,"stock":3},{"id":"battery-vivo-b-s2","name":"B-S2","model":"Vivo","category":"BATTERY","price":0.0,"stock":2},{"id":"battery-vivo-bt6","name":"BT6","model":"Vivo","category":"BATTERY","price":0.0,"stock":1},{"id":"battery-vivo-bt7","name":"BT7","model":"Vivo","category":"BATTERY","price":0.0,"stock":3},{"id":"battery-vivo-bb1","name":"BB1","model":"Vivo","category":"BATTERY","price":0.0,"stock":1},{"id":"battery-vivo-bb2","name":"BB2","model":"Vivo","category":"BATTERY","price":0.0,"stock":3},{"id":"battery-vivo-bs1","name":"BS1","model":"Vivo","category":"BATTERY","price":0.0,"stock":1},{"id":"battery-vivo-bs2","name":"BS2","model":"Vivo","category":"BATTERY","price":0.0,"stock":1},{"id":"battery-vivo-bs7","name":"BS7","model":"Vivo","category":"BATTERY","price":0.0,"stock":1},{"id":"battery-vivo-bx8","name":"BX8","model":"Vivo","category":"BATTERY","price":0.0,"stock":2},{"id":"battery-vivo-bm3","name":"BM3","model":"Vivo","category":"BATTERY","price":0.0,"stock":3},{"id":"battery-vivo-bk3","name":"BK3","model":"Vivo","category":"BATTERY","price":0.0,"stock":2},{"id":"battery-vivo-bq7","name":"BQ7","model":"Vivo","category":"BATTERY","price":0.0,"stock":2},{"id":"battery-vivo-ba33","name":"BA33","model":"Vivo","category":"BATTERY","price":0.0,"stock":1},{"id":"battery-vivo-by1","name":"BY1","model":"Vivo","category":"BATTERY","price":0.0,"stock":1},{"id":"battery-vivo-bv0","name":"BV0","model":"Vivo","category":"BATTERY","price":0.0,"stock":1},{"id":"battery-vivo-bz5","name":"BZ5","model":"Vivo","category":"BATTERY","price":0.0,"stock":1},{"id":"battery-vivo-be8","name":"BE8","model":"Vivo","category":"BATTERY","price":0.0,"stock":1},{"id":"battery-vivo-bp45","name":"BP45","model":"Vivo","category":"BATTERY","price":0.0,"stock":0},{"id":"battery-vivo-bd5","name":"BD5","model":"Vivo","category":"BATTERY","price":0.0,"stock":1},{"id":"battery-vivo-br3","name":"BR3","model":"Vivo","category":"BATTERY","price":0.0,"stock":1},{"id":"battery-vivo-bn8","name":"BN8","model":"Vivo","category":"BATTERY","price":0.0,"stock":1},{"id":"battery-vivo-ba08","name":"ba08","model":"Vivo","category":"BATTERY","price":0.0,"stock":1},{"id":"battery-vivo-b-z7","name":"B-z7","model":"Vivo","category":"BATTERY","price":0.0,"stock":1},{"id":"battery-vivo-ba-10","name":"ba-10","model":"Vivo","category":"BATTERY","price":0.0,"stock":1},{"id":"battery-vivo-ba-45","name":"ba-45","model":"Vivo","category":"BATTERY","price":0.0,"stock":1},{"id":"battery-vivo-ba-33","name":"BA-33","model":"Vivo","category":"BATTERY","price":0.0,"stock":1},{"id":"battery-vivo-ba19","name":"Ba19","model":"Vivo","category":"BATTERY","price":0.0,"stock":1},{"id":"battery-vivo-ba515","name":"BA515","model":"Vivo","category":"BATTERY","price":0.0,"stock":1},{"id":"battery-oppo-blp615","name":"BLP615","model":"Oppo","category":"BATTERY","price":0.0,"stock":3},{"id":"battery-oppo-blp693","name":"BLP693","model":"Oppo","category":"BATTERY","price":0.0,"stock":6},{"id":"battery-oppo-blp685","name":"BLP685","model":"Oppo","category":"BATTERY","price":0.0,"stock":2},{"id":"battery-oppo-blp637","name":"BLP637","model":"Oppo","category":"BATTERY","price":0.0,"stock":1},{"id":"battery-oppo-blp631","name":"BLP631","model":"Oppo","category":"BATTERY","price":0.0,"stock":1},{"id":"battery-oppo-blp673","name":"BLP673","model":"Oppo","category":"BATTERY","price":0.0,"stock":2},{"id":"battery-oppo-blp681","name":"BLP681","model":"Oppo","category":"BATTERY","price":0.0,"stock":2},{"id":"battery-oppo-blp657","name":"BLP657","model":"Oppo","category":"BATTERY","price":0.0,"stock":3},{"id":"battery-oppo-blp697","name":"BLP697","model":"Oppo","category":"BATTERY","price":0.0,"stock":1},{"id":"battery-oppo-blp665","name":"BLP665","model":"Oppo","category":"BATTERY","price":0.0,"stock":3},{"id":"battery-oppo-blp683","name":"BLP683","model":"Oppo","category":"BATTERY","price":0.0,"stock":1},{"id":"battery-oppo-blp711","name":"BLP711","model":"Oppo","category":"BATTERY","price":0.0,"stock":3},{"id":"battery-oppo-blp727","name":"BLP727","model":"Oppo","category":"BATTERY","price":0.0,"stock":3},{"id":"battery-oppo-blp729","name":"BLP729","model":"Oppo","category":"BATTERY","price":0.0,"stock":2},{"id":"battery-oppo-blp731","name":"BLP731","model":"Oppo","category":"BATTERY","price":0.0,"stock":1},{"id":"battery-oppo-blp757","name":"BLP757","model":"Oppo","category":"BATTERY","price":0.0,"stock":1},{"id":"battery-oppo-blp713","name":"BLP713","model":"Oppo","category":"BATTERY","price":0.0,"stock":1},{"id":"battery-oppo-blp781","name":"BLP781","model":"Oppo","category":"BATTERY","price":0.0,"stock":1},{"id":"battery-oppo-blp765","name":"BLP765","model":"Oppo","category":"BATTERY","price":0.0,"stock":1},{"id":"battery-oppo-blp723","name":"BLP723","model":"Oppo","category":"BATTERY","price":0.0,"stock":1},{"id":"battery-oppo-blp793","name":"BLP793","model":"Oppo","category":"BATTERY","price":0.0,"stock":4},{"id":"battery-oppo-blp771","name":"BLP771","model":"Oppo","category":"BATTERY","price":0.0,"stock":3},{"id":"battery-oppo-blp785","name":"BLP785","model":"Oppo","category":"BATTERY","price":0.0,"stock":1},{"id":"battery-oppo-blp791","name":"BLP791","model":"Oppo","category":"BATTERY","price":0.0,"stock":1},{"id":"battery-oppo-blp775","name":"BLP775","model":"Oppo","category":"BATTERY","price":0.0,"stock":1},{"id":"battery-oppo-blp877","name":"BLP877","model":"Oppo","category":"BATTERY","price":0.0,"stock":4},{"id":"battery-oppo-blp817","name":"BLP817","model":"Oppo","category":"BATTERY","price":0.0,"stock":8},{"id":"battery-oppo-blp805","name":"BLP805","model":"Oppo","category":"BATTERY","price":0.0,"stock":4},{"id":"battery-oppo-blp807","name":"BLP807","model":"Oppo","category":"BATTERY","price":0.0,"stock":2},{"id":"battery-oppo-blp841","name":"BLP841","model":"Oppo","category":"BATTERY","price":0.0,"stock":2},{"id":"battery-oppo-blp819","name":"BLP819","model":"Oppo","category":"BATTERY","price":0.0,"stock":3},{"id":"battery-oppo-blp803","name":"BLP803","model":"Oppo","category":"BATTERY","price":0.0,"stock":4},{"id":"battery-oppo-blp883","name":"BLP883","model":"Oppo","category":"BATTERY","price":0.0,"stock":2},{"id":"battery-oppo-blp837","name":"BLP837","model":"Oppo","category":"BATTERY","price":0.0,"stock":1},{"id":"battery-oppo-blp829","name":"BLP829","model":"Oppo","category":"BATTERY","price":0.0,"stock":1},{"id":"battery-oppo-blp857","name":"BLP857","model":"Oppo","category":"BATTERY","price":0.0,"stock":1},{"id":"battery-oppo-blp876","name":"BLP876","model":"Oppo","category":"BATTERY","price":0.0,"stock":1},{"id":"battery-oppo-blp861","name":"BLP861","model":"Oppo","category":"BATTERY","price":0.0,"stock":1},{"id":"battery-oppo-blp815","name":"BLP815","model":"Oppo","category":"BATTERY","price":0.0,"stock":1},{"id":"battery-oppo-blp885","name":"BLP885","model":"Oppo","category":"BATTERY","price":0.0,"stock":2},{"id":"battery-oppo-blp-a17","name":"BLP A17","model":"Oppo","category":"BATTERY","price":0.0,"stock":2},{"id":"battery-oppo-blp-a19","name":"BLP A19","model":"Oppo","category":"BATTERY","price":0.0,"stock":0},{"id":"battery-oppo-blp-a77","name":"BLP A77","model":"Oppo","category":"BATTERY","price":0.0,"stock":2},{"id":"battery-oppo-blp-b21","name":"BLP- B21","model":"Oppo","category":"BATTERY","price":0.0,"stock":1},{"id":"battery-oppo-blp-a21","name":"BLP-A21","model":"Oppo","category":"BATTERY","price":0.0,"stock":1},{"id":"battery-oppo-blp-b47","name":"BLP-B47","model":"Oppo","category":"BATTERY","price":0.0,"stock":2},{"id":"battery-oppo-blp923","name":"BLP923","model":"Oppo","category":"BATTERY","price":0.0,"stock":4},{"id":"battery-oppo-blp907","name":"BLP907","model":"Oppo","category":"BATTERY","price":0.0,"stock":0},{"id":"battery-oppo-blp911","name":"BLP911","model":"Oppo","category":"BATTERY","price":0.0,"stock":4},{"id":"battery-oppo-blp999","name":"BLP999","model":"Oppo","category":"BATTERY","price":0.0,"stock":1},{"id":"battery-oppo-blp927","name":"BLP927","model":"Oppo","category":"BATTERY","price":0.0,"stock":1},{"id":"battery-oppo-blp917","name":"BLP917","model":"Oppo","category":"BATTERY","price":0.0,"stock":1},{"id":"battery-oppo-blp933","name":"BLP933","model":"Oppo","category":"BATTERY","price":0.0,"stock":1},{"id":"battery-oppo-blp989","name":"BLP989","model":"Oppo","category":"BATTERY","price":0.0,"stock":1},{"id":"battery-oppo-blp985","name":"BLP985","model":"Oppo","category":"BATTERY","price":0.0,"stock":1},{"id":"battery-oppo-blp915","name":"BLP915","model":"Oppo","category":"BATTERY","price":0.0,"stock":1},{"id":"battery-oppo-blp905","name":"BLP905","model":"Oppo","category":"BATTERY","price":0.0,"stock":1},{"id":"battery-samsung-a10","name":"A10","model":"Samsung","category":"BATTERY","price":0.0,"stock":2},{"id":"battery-samsung-a10s","name":"A10S","model":"Samsung","category":"BATTERY","price":0.0,"stock":2},{"id":"battery-samsung-s20fe","name":"S20FE","model":"Samsung","category":"BATTERY","price":0.0,"stock":2},{"id":"battery-samsung-m02","name":"M02","model":"Samsung","category":"BATTERY","price":0.0,"stock":2},{"id":"battery-samsung-m01-core","name":"M01 CORE","model":"Samsung","category":"BATTERY","price":0.0,"stock":2},{"id":"battery-samsung-a51","name":"A51","model":"Samsung","category":"BATTERY","price":0.0,"stock":0},{"id":"battery-samsung-j2","name":"J2","model":"Samsung","category":"BATTERY","price":0.0,"stock":2},{"id":"battery-samsung-j7-prime","name":"J7 PRIME","model":"Samsung","category":"BATTERY","price":0.0,"stock":2},{"id":"battery-samsung-a50","name":"A50","model":"Samsung","category":"BATTERY","price":0.0,"stock":1},{"id":"battery-samsung-j5","name":"J5","model":"Samsung","category":"BATTERY","price":0.0,"stock":0},{"id":"battery-samsung-s8","name":"S8+","model":"Samsung","category":"BATTERY","price":0.0,"stock":1},{"id":"battery-samsung-j6","name":"J6","model":"Samsung","category":"BATTERY","price":0.0,"stock":1},{"id":"battery-samsung-s6","name":"S6","model":"Samsung","category":"BATTERY","price":0.0,"stock":1},{"id":"battery-samsung-a14-5g","name":"A14 5G","model":"Samsung","category":"BATTERY","price":0.0,"stock":1},{"id":"battery-samsung-j7","name":"J7","model":"Samsung","category":"BATTERY","price":0.0,"stock":1},{"id":"battery-samsung-a14","name":"A14","model":"Samsung","category":"BATTERY","price":0.0,"stock":1},{"id":"battery-samsung-a31","name":"A31","model":"Samsung","category":"BATTERY","price":0.0,"stock":1},{"id":"battery-samsung-m11","name":"M11","model":"Samsung","category":"BATTERY","price":0.0,"stock":1},{"id":"battery-samsung-a03-a03-c","name":"A03 A03 C","model":"Samsung","category":"BATTERY","price":0.0,"stock":2},{"id":"battery-samsung-slc-51","name":"SLC 51","model":"Samsung","category":"BATTERY","price":0.0,"stock":1},{"id":"battery-samsung-a52","name":"A52","model":"Samsung","category":"BATTERY","price":0.0,"stock":1},{"id":"battery-samsung-m40","name":"M40","model":"Samsung","category":"BATTERY","price":0.0,"stock":1},{"id":"battery-samsung-sm-ba-426","name":"SM BA 426","model":"Samsung","category":"BATTERY","price":0.0,"stock":1},{"id":"battery-samsung-sm-ba-217","name":"SM BA 217","model":"Samsung","category":"BATTERY","price":0.0,"stock":1},{"id":"battery-samsung-eb-bn1146","name":"EB BN1146","model":"Samsung","category":"BATTERY","price":0.0,"stock":2},{"id":"battery-samsung-wt-s-n28","name":"WT S- N28","model":"Samsung","category":"BATTERY","price":0.0,"stock":1},{"id":"battery-techno-infinix-keypad-bl-5c","name":"BL-5C","model":"Techno/ infinix/keypad","category":"BATTERY","price":0.0,"stock":4},{"id":"battery-techno-infinix-keypad-x200","name":"X200","model":"Techno/ infinix/keypad","category":"BATTERY","price":0.0,"stock":2},{"id":"battery-techno-infinix-keypad-l700","name":"L700","model":"Techno/ infinix/keypad","category":"BATTERY","price":0.0,"stock":3},{"id":"battery-techno-infinix-keypad-f90","name":"F90","model":"Techno/ infinix/keypad","category":"BATTERY","price":0.0,"stock":9},{"id":"battery-techno-infinix-keypad-jio-bharat","name":"JIO BHARAT","model":"Techno/ infinix/keypad","category":"BATTERY","price":0.0,"stock":4},{"id":"battery-techno-infinix-keypad-jio","name":"JIO","model":"Techno/ infinix/keypad","category":"BATTERY","price":0.0,"stock":2},{"id":"battery-techno-infinix-keypad-bl-48dx","name":"BL-48DX","model":"Techno/ infinix/keypad","category":"BATTERY","price":0.0,"stock":2},{"id":"battery-techno-infinix-keypad-58bt","name":"58BT","model":"Techno/ infinix/keypad","category":"BATTERY","price":0.0,"stock":3},{"id":"battery-techno-infinix-keypad-leb024","name":"LEB024","model":"Techno/ infinix/keypad","category":"BATTERY","price":0.0,"stock":3},{"id":"battery-techno-infinix-keypad-k9-x1","name":"K9/X1","model":"Techno/ infinix/keypad","category":"BATTERY","price":0.0,"stock":4},{"id":"battery-techno-infinix-keypad-19ci","name":"19CI","model":"Techno/ infinix/keypad","category":"BATTERY","price":0.0,"stock":2},{"id":"battery-techno-infinix-keypad-49fx","name":"49FX","model":"Techno/ infinix/keypad","category":"BATTERY","price":0.0,"stock":2},{"id":"battery-techno-infinix-keypad-25bi","name":"25BI","model":"Techno/ infinix/keypad","category":"BATTERY","price":0.0,"stock":1},{"id":"battery-techno-infinix-keypad-58bx","name":"58BX","model":"Techno/ infinix/keypad","category":"BATTERY","price":0.0,"stock":2},{"id":"battery-techno-infinix-keypad-58ct","name":"58CT","model":"Techno/ infinix/keypad","category":"BATTERY","price":0.0,"stock":1},{"id":"battery-techno-infinix-keypad-11di","name":"11DI","model":"Techno/ infinix/keypad","category":"BATTERY","price":0.0,"stock":1},{"id":"battery-techno-infinix-keypad-39lt","name":"39LT","model":"Techno/ infinix/keypad","category":"BATTERY","price":0.0,"stock":1},{"id":"battery-techno-infinix-keypad-bl-34ct","name":"BL 34CT","model":"Techno/ infinix/keypad","category":"BATTERY","price":0.0,"stock":1},{"id":"battery-techno-infinix-keypad-30ut","name":"30UT","model":"Techno/ infinix/keypad","category":"BATTERY","price":0.0,"stock":1},{"id":"battery-techno-infinix-keypad-spark-i7-i8","name":"SPARK I7/I8","model":"Techno/ infinix/keypad","category":"BATTERY","price":0.0,"stock":1},{"id":"battery-techno-infinix-keypad-49nt","name":"49NT","model":"Techno/ infinix/keypad","category":"BATTERY","price":0.0,"stock":1},{"id":"battery-techno-infinix-keypad-49ft","name":"49FT","model":"Techno/ infinix/keypad","category":"BATTERY","price":0.0,"stock":1},{"id":"battery-techno-infinix-keypad-bp-4l","name":"BP 4L","model":"Techno/ infinix/keypad","category":"BATTERY","price":0.0,"stock":1},{"id":"battery-techno-infinix-keypad-z60","name":"Z60","model":"Techno/ infinix/keypad","category":"BATTERY","price":0.0,"stock":1},{"id":"battery-techno-infinix-keypad-29bi","name":"29BI","model":"Techno/ infinix/keypad","category":"BATTERY","price":0.0,"stock":1},{"id":"battery-techno-infinix-keypad-29bt","name":"29BT","model":"Techno/ infinix/keypad","category":"BATTERY","price":0.0,"stock":1},{"id":"battery-techno-infinix-keypad-24ei","name":"24EI","model":"Techno/ infinix/keypad","category":"BATTERY","price":0.0,"stock":1},{"id":"battery-techno-infinix-keypad-hg40","name":"HG40","model":"Techno/ infinix/keypad","category":"BATTERY","price":0.0,"stock":1},{"id":"battery-techno-infinix-keypad-8x","name":"8X","model":"Techno/ infinix/keypad","category":"BATTERY","price":0.0,"stock":1},{"id":"battery-techno-infinix-keypad-p9-lite","name":"P9 LITE","model":"Techno/ infinix/keypad","category":"BATTERY","price":0.0,"stock":2},{"id":"battery-apple-6s","name":"6S","model":"Apple","category":"BATTERY","price":0.0,"stock":2},{"id":"battery-apple-6g","name":"6G","model":"Apple","category":"BATTERY","price":0.0,"stock":1},{"id":"battery-apple-6sp","name":"6SP","model":"Apple","category":"BATTERY","price":0.0,"stock":1},{"id":"battery-apple-5s","name":"5S","model":"Apple","category":"BATTERY","price":0.0,"stock":1},{"id":"battery-apple-7g","name":"7G","model":"Apple","category":"BATTERY","price":0.0,"stock":4},{"id":"battery-apple-7p","name":"7P","model":"Apple","category":"BATTERY","price":0.0,"stock":2},{"id":"battery-apple-8g","name":"8G","model":"Apple","category":"BATTERY","price":0.0,"stock":1},{"id":"battery-apple-xs","name":"XS","model":"Apple","category":"BATTERY","price":0.0,"stock":1},{"id":"battery-apple-xr","name":"XR","model":"Apple","category":"BATTERY","price":0.0,"stock":1},{"id":"battery-apple-x","name":"X","model":"Apple","category":"BATTERY","price":0.0,"stock":3},{"id":"battery-apple-11-pro","name":"11 PRO","model":"Apple","category":"BATTERY","price":0.0,"stock":1},{"id":"battery-apple-11g","name":"11G","model":"Apple","category":"BATTERY","price":0.0,"stock":1},{"id":"battery-apple-14-pro","name":"14 PRO","model":"Apple","category":"BATTERY","price":0.0,"stock":1},{"id":"battery-apple-13-pro","name":"13 PRO","model":"Apple","category":"BATTERY","price":0.0,"stock":1},{"id":"folder-mi-note-7","name":"NOTE 7","model":"MI","category":"FOLDER","price":0.0,"stock":3},{"id":"folder-mi-note-11-4g-org","name":"Note 11 [4G]ORG","model":"MI","category":"FOLDER","price":0.0,"stock":2},{"id":"folder-mi-note-11-4g","name":"NOTE 11 [4G]","model":"MI","category":"FOLDER","price":0.0,"stock":2},{"id":"folder-mi-note-10-pro","name":"NOTE 10 PRO","model":"MI","category":"FOLDER","price":0.0,"stock":5},{"id":"folder-mi-note-10-4g","name":"NOTE 10 [4G]","model":"MI","category":"FOLDER","price":0.0,"stock":1},{"id":"folder-mi-12c","name":"12C","model":"MI","category":"FOLDER","price":0.0,"stock":3},{"id":"folder-mi-a1-old","name":"A1 old","model":"MI","category":"FOLDER","price":0.0,"stock":1},{"id":"folder-mi-a1-a2-new","name":"A1|A2 NEW","model":"MI","category":"FOLDER","price":0.0,"stock":5},{"id":"folder-mi-a2-old","name":"A2 old","model":"MI","category":"FOLDER","price":0.0,"stock":2},{"id":"folder-mi-note-3","name":"NOTE 3","model":"MI","category":"FOLDER","price":0.0,"stock":1},{"id":"folder-mi-note-4","name":"NOTE 4","model":"MI","category":"FOLDER","price":0.0,"stock":4},{"id":"folder-mi-note-12","name":"NOTE 12","model":"MI","category":"FOLDER","price":0.0,"stock":1},{"id":"folder-mi-11i","name":"11i","model":"MI","category":"FOLDER","price":0.0,"stock":2},{"id":"folder-mi-y1","name":"Y1","model":"MI","category":"FOLDER","price":0.0,"stock":2},{"id":"folder-mi-mi-note-12-pro-pro-plus","name":"mi note 12 pro,pro plus","model":"MI","category":"FOLDER","price":0.0,"stock":1},{"id":"folder-mi-y1-lite","name":"Y1 Lite","model":"MI","category":"FOLDER","price":0.0,"stock":1},{"id":"folder-mi-note-5","name":"NOTE 5","model":"MI","category":"FOLDER","price":0.0,"stock":3},{"id":"folder-mi-mi-note-5pro","name":"mi note 5pro","model":"MI","category":"FOLDER","price":0.0,"stock":1},{"id":"folder-mi-mi-13","name":"mi 13","model":"MI","category":"FOLDER","price":0.0,"stock":3},{"id":"folder-mi-note-13-pro-5g","name":"NOTE 13 PRO [5G]","model":"MI","category":"FOLDER","price":0.0,"stock":1},{"id":"folder-mi-mi-note-13-5g","name":"mi note 13 5G","model":"MI","category":"FOLDER","price":0.0,"stock":2},{"id":"folder-mi-mi-note-13-pro-4g","name":"mi note 13 pro 4g","model":"MI","category":"FOLDER","price":0.0,"stock":1},{"id":"folder-mi-mi-note-13-4g","name":"mi note 13 4g","model":"MI","category":"FOLDER","price":0.0,"stock":4},{"id":"folder-mi-mi-note-13-pro-plus","name":"mi note 13 pro plus","model":"MI","category":"FOLDER","price":0.0,"stock":1},{"id":"folder-mi-note-8-pro","name":"NOTE 8 PRO","model":"MI","category":"FOLDER","price":0.0,"stock":3},{"id":"folder-mi-note-9","name":"NOTE 9|","model":"MI","category":"FOLDER","price":0.0,"stock":2},{"id":"folder-mi-note-9-pro","name":"note 9 pro","model":"MI","category":"FOLDER","price":0.0,"stock":5},{"id":"folder-mi-k20-k20-pro-f1","name":"K20|K20 PRO|F1","model":"MI","category":"FOLDER","price":0.0,"stock":2},{"id":"folder-mi-mi-13c","name":"Mi 13c","model":"MI","category":"FOLDER","price":0.0,"stock":5},{"id":"folder-mi-k50i","name":"k50i,","model":"MI","category":"FOLDER","price":0.0,"stock":1},{"id":"folder-mi-note-8","name":"NOTE 8","model":"MI","category":"FOLDER","price":0.0,"stock":0},{"id":"folder-mi-7a","name":"7A","model":"MI","category":"FOLDER","price":0.0,"stock":2},{"id":"folder-mi-9-prime","name":"9 PRIME","model":"MI","category":"FOLDER","price":0.0,"stock":4},{"id":"folder-mi-5a-a5-new-c71","name":"5A|A5 NEW|C71","model":"MI","category":"FOLDER","price":0.0,"stock":4},{"id":"folder-mi-mi-6-note-pro","name":"MI 6 note PRO","model":"MI","category":"FOLDER","price":0.0,"stock":1},{"id":"folder-mi-mi-10-mi-10-prime","name":"MI 10 mi 10 prime","model":"MI","category":"FOLDER","price":0.0,"stock":7},{"id":"folder-mi-mi-12-poco-6-pro","name":"MI 12 | POCO 6 PRO","model":"MI","category":"FOLDER","price":0.0,"stock":2},{"id":"folder-mi-9a","name":"9A","model":"MI","category":"FOLDER","price":0.0,"stock":3},{"id":"folder-mi-9-power","name":"9 POWER","model":"MI","category":"FOLDER","price":0.0,"stock":2},{"id":"folder-mi-mi-7-y3","name":"MI 7 |Y3","model":"MI","category":"FOLDER","price":0.0,"stock":8},{"id":"folder-mi-a3-new","name":"A3 NEW","model":"MI","category":"FOLDER","price":0.0,"stock":7},{"id":"folder-mi-a3-old","name":"a3 old","model":"MI","category":"FOLDER","price":0.0,"stock":3},{"id":"folder-mi-x2","name":"x2","model":"MI","category":"FOLDER","price":0.0,"stock":1},{"id":"folder-mi-x3","name":"x3","model":"MI","category":"FOLDER","price":0.0,"stock":1},{"id":"folder-mi-x6pro","name":"x6pro","model":"MI","category":"FOLDER","price":0.0,"stock":1},{"id":"folder-mi-11-prime-m4","name":"11 PRIME | M4","model":"MI","category":"FOLDER","price":0.0,"stock":3},{"id":"folder-mi-mi-5a","name":"mi 5a","model":"MI","category":"FOLDER","price":0.0,"stock":0},{"id":"folder-mi-4a","name":"4A","model":"MI","category":"FOLDER","price":0.0,"stock":3},{"id":"folder-mi-mi-5","name":"MI 5","model":"MI","category":"FOLDER","price":0.0,"stock":2},{"id":"folder-mi-11-i-5g-11-prime-5g","name":"11 i [5G] | 11 PRIME [5G]","model":"MI","category":"FOLDER","price":0.0,"stock":0},{"id":"folder-mi-14-c","name":"14 C","model":"MI","category":"FOLDER","price":0.0,"stock":5},{"id":"folder-mi-mi-10-pro","name":"MI 10 PRO","model":"MI","category":"FOLDER","price":0.0,"stock":3},{"id":"folder-mi-8a","name":"8A","model":"MI","category":"FOLDER","price":0.0,"stock":3},{"id":"folder-mi-10-prime","name":"10 PRIME","model":"MI","category":"FOLDER","price":0.0,"stock":2},{"id":"folder-mi-mi-15-poco-7","name":"mi 15,poco 7+","model":"MI","category":"FOLDER","price":0.0,"stock":2},{"id":"folder-mi-mi-15c","name":"mi 15c","model":"MI","category":"FOLDER","price":0.0,"stock":1},{"id":"folder-vivo-y22-y28s","name":"Y22|Y28s","model":"Vivo","category":"FOLDER","price":0.0,"stock":3},{"id":"folder-vivo-y27-y27","name":"Y27|Y27","model":"Vivo","category":"FOLDER","price":0.0,"stock":4},{"id":"folder-vivo-v17","name":"V17","model":"Vivo","category":"FOLDER","price":0.0,"stock":2},{"id":"folder-vivo-y02","name":"Y02","model":"Vivo","category":"FOLDER","price":0.0,"stock":8},{"id":"folder-vivo-y03","name":"Y03","model":"Vivo","category":"FOLDER","price":0.0,"stock":5},{"id":"folder-vivo-y100-y200","name":"Y100|Y200","model":"Vivo","category":"FOLDER","price":0.0,"stock":4},{"id":"folder-vivo-y300","name":"Y300","model":"Vivo","category":"FOLDER","price":0.0,"stock":2},{"id":"folder-vivo-y16-y21-y20","name":"Y16/y21/y20","model":"Vivo","category":"FOLDER","price":0.0,"stock":4},{"id":"folder-vivo-y04","name":"y04","model":"Vivo","category":"FOLDER","price":0.0,"stock":10},{"id":"folder-vivo-y51","name":"Y51","model":"Vivo","category":"FOLDER","price":0.0,"stock":1},{"id":"folder-vivo-t1-5g-og","name":"T1 5g  OG","model":"Vivo","category":"FOLDER","price":0.0,"stock":3},{"id":"folder-vivo-z1-pro","name":"Z1 Pro","model":"Vivo","category":"FOLDER","price":0.0,"stock":2},{"id":"folder-vivo-y35-y51-y33s-t1-5g","name":"Y35 /y51/Y33S t1 5g","model":"Vivo","category":"FOLDER","price":0.0,"stock":6},{"id":"folder-vivo-t3x","name":"T3X","model":"Vivo","category":"FOLDER","price":0.0,"stock":2},{"id":"folder-vivo-y29","name":"Y29","model":"Vivo","category":"FOLDER","price":0.0,"stock":2},{"id":"folder-vivo-y19","name":"Y19","model":"Vivo","category":"FOLDER","price":0.0,"stock":1},{"id":"folder-vivo-s1-pro","name":"S1 PRO","model":"Vivo","category":"FOLDER","price":0.0,"stock":4},{"id":"folder-vivo-y12","name":"Y12","model":"Vivo","category":"FOLDER","price":0.0,"stock":4},{"id":"folder-vivo-v15","name":"V15","model":"Vivo","category":"FOLDER","price":0.0,"stock":3},{"id":"folder-vivo-y91-y93","name":"Y91|Y93","model":"Vivo","category":"FOLDER","price":0.0,"stock":3},{"id":"folder-vivo-t1-5g","name":"T1 [5G]","model":"Vivo","category":"FOLDER","price":0.0,"stock":0},{"id":"folder-vivo-v23","name":"V23","model":"Vivo","category":"FOLDER","price":0.0,"stock":3},{"id":"folder-vivo-y71-y74","name":"Y71|Y74","model":"Vivo","category":"FOLDER","price":0.0,"stock":2},{"id":"folder-vivo-v9-y85","name":"V9/y85","model":"Vivo","category":"FOLDER","price":0.0,"stock":3},{"id":"folder-vivo-y30-y50","name":"Y30/y50","model":"Vivo","category":"FOLDER","price":0.0,"stock":3},{"id":"folder-vivo-v21-5g","name":"V21 [5G]","model":"Vivo","category":"FOLDER","price":0.0,"stock":4},{"id":"folder-vivo-y79","name":"y79","model":"Vivo","category":"FOLDER","price":0.0,"stock":2},{"id":"folder-vivo-v29-v29-pro","name":"V29|V29 PRO","model":"Vivo","category":"FOLDER","price":0.0,"stock":2},{"id":"folder-vivo-v7","name":"V7","model":"Vivo","category":"FOLDER","price":0.0,"stock":1},{"id":"folder-vivo-y81-y83","name":"y81|y83","model":"Vivo","category":"FOLDER","price":0.0,"stock":2},{"id":"folder-vivo-y53-old","name":"Y53 old","model":"Vivo","category":"FOLDER","price":0.0,"stock":5},{"id":"folder-vivo-y69","name":"Y69","model":"Vivo","category":"FOLDER","price":0.0,"stock":2},{"id":"folder-vivo-y55-old","name":"y55 old","model":"Vivo","category":"FOLDER","price":0.0,"stock":1},{"id":"folder-vivo-v5","name":"V5","model":"Vivo","category":"FOLDER","price":0.0,"stock":1},{"id":"folder-vivo-y66-y85-v9-v7","name":"y66|y85|v9|v7+","model":"Vivo","category":"FOLDER","price":0.0,"stock":0},{"id":"folder-vivo-v20","name":"v20","model":"Vivo","category":"FOLDER","price":0.0,"stock":2},{"id":"folder-vivo-y21","name":"y21","model":"Vivo","category":"FOLDER","price":0.0,"stock":3},{"id":"folder-vivo-t4x-5g","name":"T4x (5g)","model":"Vivo","category":"FOLDER","price":0.0,"stock":2},{"id":"folder-vivo-y39","name":"Y39","model":"Vivo","category":"FOLDER","price":0.0,"stock":2},{"id":"folder-oppo-realme-c11","name":"C11","model":"Oppo | Realme","category":"FOLDER","price":0.0,"stock":4},{"id":"folder-oppo-realme-rm-9i-5g-n9-pro","name":"RM 9i [5G] | N9 PRO","model":"Oppo | Realme","category":"FOLDER","price":0.0,"stock":2},{"id":"folder-oppo-realme-rm-12-5g-12x-c67","name":"RM 12 [5G] | 12X | C67","model":"Oppo | Realme","category":"FOLDER","price":0.0,"stock":4},{"id":"folder-oppo-realme-rm-3-pro","name":"RM 3 PRO","model":"Oppo | Realme","category":"FOLDER","price":0.0,"stock":4},{"id":"folder-oppo-realme-a53-a54-5g-a74","name":"A53| A54 [5G]/A74","model":"Oppo | Realme","category":"FOLDER","price":0.0,"stock":7},{"id":"folder-oppo-realme-a79-5g","name":"A79 [5G]","model":"Oppo | Realme","category":"FOLDER","price":0.0,"stock":3},{"id":"folder-oppo-realme-c3-kong","name":"C3 [KONG]","model":"Oppo | Realme","category":"FOLDER","price":0.0,"stock":3},{"id":"folder-oppo-realme-f19","name":"F19","model":"Oppo | Realme","category":"FOLDER","price":0.0,"stock":7},{"id":"folder-oppo-realme-a52","name":"A52","model":"Oppo | Realme","category":"FOLDER","price":0.0,"stock":2},{"id":"folder-oppo-realme-c21y","name":"C21Y","model":"Oppo | Realme","category":"FOLDER","price":0.0,"stock":6},{"id":"folder-oppo-realme-rm-12-pro","name":"RM 12 PRO +","model":"Oppo | Realme","category":"FOLDER","price":0.0,"stock":6},{"id":"folder-oppo-realme-a53-a54","name":"A53 | A54","model":"Oppo | Realme","category":"FOLDER","price":0.0,"stock":3},{"id":"folder-oppo-realme-a16","name":"A16","model":"Oppo | Realme","category":"FOLDER","price":0.0,"stock":4},{"id":"folder-oppo-realme-rm-6","name":"RM 6","model":"Oppo | Realme","category":"FOLDER","price":0.0,"stock":4},{"id":"folder-oppo-realme-c31","name":"C31","model":"Oppo | Realme","category":"FOLDER","price":0.0,"stock":7},{"id":"folder-oppo-realme-c20","name":"C20","model":"Oppo | Realme","category":"FOLDER","price":0.0,"stock":6},{"id":"folder-oppo-realme-a3s","name":"A3S","model":"Oppo | Realme","category":"FOLDER","price":0.0,"stock":2},{"id":"folder-oppo-realme-c30","name":"C30","model":"Oppo | Realme","category":"FOLDER","price":0.0,"stock":3},{"id":"folder-oppo-realme-c55","name":"C55","model":"Oppo | Realme","category":"FOLDER","price":0.0,"stock":6},{"id":"folder-oppo-realme-a5s","name":"A5S","model":"Oppo | Realme","category":"FOLDER","price":0.0,"stock":3},{"id":"folder-oppo-realme-rm-8i","name":"RM 8i","model":"Oppo | Realme","category":"FOLDER","price":0.0,"stock":1},{"id":"folder-oppo-realme-rm-10-pro","name":"RM 10 PRO","model":"Oppo | Realme","category":"FOLDER","price":0.0,"stock":5},{"id":"folder-oppo-realme-a76-a36","name":"A76 | A36","model":"Oppo | Realme","category":"FOLDER","price":0.0,"stock":5},{"id":"folder-oppo-realme-rm-8-5g","name":"RM 8[5G]","model":"Oppo | Realme","category":"FOLDER","price":0.0,"stock":5},{"id":"folder-oppo-realme-a57","name":"A57","model":"Oppo | Realme","category":"FOLDER","price":0.0,"stock":3},{"id":"folder-oppo-realme-nr-30-pro","name":"NR 30 PRO","model":"Oppo | Realme","category":"FOLDER","price":0.0,"stock":4},{"id":"folder-oppo-realme-c3","name":"C3","model":"Oppo | Realme","category":"FOLDER","price":0.0,"stock":7},{"id":"folder-oppo-realme-f11-pro","name":"F11 PRO","model":"Oppo | Realme","category":"FOLDER","price":0.0,"stock":3},{"id":"folder-oppo-realme-a1k-c2","name":"A1K | C2","model":"Oppo | Realme","category":"FOLDER","price":0.0,"stock":3},{"id":"folder-oppo-realme-f9-pro","name":"F9 PRO","model":"Oppo | Realme","category":"FOLDER","price":0.0,"stock":3},{"id":"folder-oppo-realme-a57-a71","name":"A57 | A71","model":"Oppo | Realme","category":"FOLDER","price":0.0,"stock":7},{"id":"folder-oppo-realme-a37","name":"A37","model":"Oppo | Realme","category":"FOLDER","price":0.0,"stock":5},{"id":"folder-oppo-realme-rm-1","name":"RM 1","model":"Oppo | Realme","category":"FOLDER","price":0.0,"stock":2},{"id":"folder-oppo-realme-f9","name":"F9","model":"Oppo | Realme","category":"FOLDER","price":0.0,"stock":8},{"id":"folder-oppo-realme-f15","name":"F15","model":"Oppo | Realme","category":"FOLDER","price":0.0,"stock":3},{"id":"folder-oppo-realme-a57-a36","name":"A57|A36","model":"Oppo | Realme","category":"FOLDER","price":0.0,"stock":4},{"id":"folder-oppo-realme-rm-c65","name":"RM C65","model":"Oppo | Realme","category":"FOLDER","price":0.0,"stock":7},{"id":"folder-oppo-realme-rm-14-pro-14-pro","name":"RM 14 PRO /14 PRO +","model":"Oppo | Realme","category":"FOLDER","price":0.0,"stock":6},{"id":"folder-oppo-realme-c51-c53","name":"c51/c53","model":"Oppo | Realme","category":"FOLDER","price":0.0,"stock":5},{"id":"folder-oppo-realme-one-ce2","name":"One+ce2","model":"Oppo | Realme","category":"FOLDER","price":0.0,"stock":3},{"id":"folder-samsung-j8","name":"J8","model":"Samsung","category":"FOLDER","price":0.0,"stock":2},{"id":"folder-samsung-a23","name":"A23","model":"Samsung","category":"FOLDER","price":0.0,"stock":4},{"id":"folder-samsung-a13-5g","name":"A13 [5G]","model":"Samsung","category":"FOLDER","price":0.0,"stock":6},{"id":"folder-samsung-j2-16-18","name":"J2 [16] [18]","model":"Samsung","category":"FOLDER","price":0.0,"stock":8},{"id":"folder-samsung-a01-core","name":"A01 core","model":"Samsung","category":"FOLDER","price":0.0,"stock":1},{"id":"folder-samsung-m33-5g","name":"M33 [5G]","model":"Samsung","category":"FOLDER","price":0.0,"stock":4},{"id":"folder-samsung-a16","name":"A16","model":"Samsung","category":"FOLDER","price":0.0,"stock":5},{"id":"folder-samsung-a20s","name":"A20s","model":"Samsung","category":"FOLDER","price":0.0,"stock":5},{"id":"folder-samsung-a06","name":"A06","model":"Samsung","category":"FOLDER","price":0.0,"stock":4},{"id":"folder-samsung-m20","name":"M20","model":"Samsung","category":"FOLDER","price":0.0,"stock":4},{"id":"folder-samsung-a05","name":"A05","model":"Samsung","category":"FOLDER","price":0.0,"stock":6},{"id":"folder-samsung-a05s","name":"A05s","model":"Samsung","category":"FOLDER","price":0.0,"stock":4},{"id":"folder-samsung-a02s","name":"A02S","model":"Samsung","category":"FOLDER","price":0.0,"stock":3},{"id":"folder-samsung-a30","name":"A30","model":"Samsung","category":"FOLDER","price":0.0,"stock":6},{"id":"folder-samsung-a12","name":"A12","model":"Samsung","category":"FOLDER","price":0.0,"stock":7},{"id":"folder-samsung-j7","name":"J7","model":"Samsung","category":"FOLDER","price":0.0,"stock":4},{"id":"folder-samsung-a21s","name":"A21S","model":"Samsung","category":"FOLDER","price":0.0,"stock":5},{"id":"folder-samsung-m01","name":"M01","model":"Samsung","category":"FOLDER","price":0.0,"stock":5},{"id":"folder-samsung-m30","name":"M30","model":"Samsung","category":"FOLDER","price":0.0,"stock":5},{"id":"folder-samsung-a31","name":"A31","model":"Samsung","category":"FOLDER","price":0.0,"stock":2},{"id":"folder-samsung-a03-core","name":"A03 CORE","model":"Samsung","category":"FOLDER","price":0.0,"stock":3},{"id":"folder-samsung-a24","name":"A24","model":"Samsung","category":"FOLDER","price":0.0,"stock":3},{"id":"folder-samsung-j2-j3-j5","name":"J2 | J3 | J5","model":"Samsung","category":"FOLDER","price":0.0,"stock":7},{"id":"folder-samsung-a22-4g","name":"A22 [4G]","model":"Samsung","category":"FOLDER","price":0.0,"stock":3},{"id":"folder-samsung-m32","name":"M32","model":"Samsung","category":"FOLDER","price":0.0,"stock":4},{"id":"folder-samsung-a71","name":"A71","model":"Samsung","category":"FOLDER","price":0.0,"stock":2},{"id":"folder-samsung-a20","name":"A20","model":"Samsung","category":"FOLDER","price":0.0,"stock":1},{"id":"folder-samsung-a10s","name":"A10S","model":"Samsung","category":"FOLDER","price":0.0,"stock":3},{"id":"folder-samsung-m11","name":"M11","model":"Samsung","category":"FOLDER","price":0.0,"stock":3},{"id":"folder-samsung-a10","name":"A10","model":"Samsung","category":"FOLDER","price":0.0,"stock":3},{"id":"folder-samsung-a7-2018","name":"A7 2018","model":"Samsung","category":"FOLDER","price":0.0,"stock":2},{"id":"folder-samsung-a30s","name":"A30s","model":"Samsung","category":"FOLDER","price":0.0,"stock":2},{"id":"folder-samsung-a34","name":"A34","model":"Samsung","category":"FOLDER","price":0.0,"stock":2},{"id":"folder-samsung-a22-5g","name":"A22 5g","model":"Samsung","category":"FOLDER","price":0.0,"stock":3},{"id":"folder-samsung-a32","name":"A32","model":"Samsung","category":"FOLDER","price":0.0,"stock":2},{"id":"folder-techno-infinix-x-6525-kf8","name":"X 6525 | KF8","model":"Techno\\Infinix","category":"FOLDER","price":0.0,"stock":5},{"id":"folder-techno-infinix-x6720-hot-50","name":"X6720 | HOT 50","model":"Techno\\Infinix","category":"FOLDER","price":0.0,"stock":5},{"id":"folder-techno-infinix-x622-x650","name":"X622 | X650","model":"Techno\\Infinix","category":"FOLDER","price":0.0,"stock":4},{"id":"folder-techno-infinix-x662-x698-x693-x663","name":"X662 | X698 | X693 | X663","model":"Techno\\Infinix","category":"FOLDER","price":0.0,"stock":7},{"id":"folder-techno-infinix-x655","name":"X655","model":"Techno\\Infinix","category":"FOLDER","price":0.0,"stock":3},{"id":"folder-techno-infinix-x657","name":"X657","model":"Techno\\Infinix","category":"FOLDER","price":0.0,"stock":6},{"id":"folder-techno-infinix-lc7-lc8-bf7","name":"LC7 |LC8 |BF7","model":"Techno\\Infinix","category":"FOLDER","price":0.0,"stock":5},{"id":"folder-techno-infinix-x668-5k-5j","name":"X668 | 5K | 5J","model":"Techno\\Infinix","category":"FOLDER","price":0.0,"stock":3},{"id":"folder-techno-infinix-kc1-kc6","name":"KC1 | KC6","model":"Techno\\Infinix","category":"FOLDER","price":0.0,"stock":3},{"id":"folder-techno-infinix-x682","name":"X682 | …………..","model":"Techno\\Infinix","category":"FOLDER","price":0.0,"stock":3},{"id":"folder-techno-infinix-kg7","name":"KG7","model":"Techno\\Infinix","category":"FOLDER","price":0.0,"stock":2},{"id":"folder-techno-infinix-x680-hot-9-play","name":"X680 | HOT 9 PLAY","model":"Techno\\Infinix","category":"FOLDER","price":0.0,"stock":2},{"id":"folder-techno-infinix-kg5","name":"KG5","model":"Techno\\Infinix","category":"FOLDER","price":0.0,"stock":1},{"id":"folder-techno-infinix-x652","name":"X652","model":"Techno\\Infinix","category":"FOLDER","price":0.0,"stock":2},{"id":"folder-techno-infinix-x688-x689","name":"X688 | X689","model":"Techno\\Infinix","category":"FOLDER","price":0.0,"stock":3},{"id":"folder-techno-infinix-x675-hot-11","name":"X675 | HOT 11","model":"Techno\\Infinix","category":"FOLDER","price":0.0,"stock":10},{"id":"folder-techno-infinix-x695-68","name":"X695 | 68","model":"Techno\\Infinix","category":"FOLDER","price":0.0,"stock":3},{"id":"folder-techno-infinix-x663-kf6","name":"X663 | KF6","model":"Techno\\Infinix","category":"FOLDER","price":0.0,"stock":2},{"id":"folder-techno-infinix-bb4k","name":"BB4K","model":"Techno\\Infinix","category":"FOLDER","price":0.0,"stock":2},{"id":"folder-techno-infinix-x68-16-17-19-25-26-35","name":"X68 | 16 17 19 25 26 35","model":"Techno\\Infinix","category":"FOLDER","price":0.0,"stock":9},{"id":"folder-techno-infinix-a06-a50c","name":"A06(A50c)","model":"Techno\\Infinix","category":"FOLDER","price":0.0,"stock":1},{"id":"folder-techno-infinix-x6515-x6517","name":"X6515/X6517","model":"Techno\\Infinix","category":"FOLDER","price":0.0,"stock":5},{"id":"folder-nothing-nothing-1","name":"NOTHING 1","model":"NOTHING","category":"FOLDER","price":0.0,"stock":1},{"id":"folder-nothing-nothing-2","name":"NOTHING 2","model":"NOTHING","category":"FOLDER","price":0.0,"stock":1},{"id":"folder-apple-nothing-1","name":"NOTHING 1","model":"APPLE","category":"FOLDER","price":0.0,"stock":1},{"id":"folder-apple-nothing-2","name":"NOTHING 2","model":"APPLE","category":"FOLDER","price":0.0,"stock":1},{"id":"advance-stock-unspecified-x662","name":"x662","model":"Unspecified","category":"ADVANCE STOCK","price":0.0,"stock":3},{"id":"advance-stock-unspecified-a07-5g","name":"a07 5g","model":"Unspecified","category":"ADVANCE STOCK","price":0.0,"stock":3},{"id":"advance-stock-unspecified-ce2","name":"CE2","model":"Unspecified","category":"ADVANCE STOCK","price":0.0,"stock":3},{"id":"advance-stock-unspecified-g32","name":"G32","model":"Unspecified","category":"ADVANCE STOCK","price":0.0,"stock":1},{"id":"advance-stock-unspecified-a5354","name":"A5354","model":"Unspecified","category":"ADVANCE STOCK","price":0.0,"stock":1},{"id":"advance-stock-unspecified-kg5","name":"Kg5","model":"Unspecified","category":"ADVANCE STOCK","price":0.0,"stock":2},{"id":"advance-stock-unspecified-a57","name":"A57","model":"Unspecified","category":"ADVANCE STOCK","price":0.0,"stock":4},{"id":"advance-stock-unspecified-c50","name":"C50","model":"Unspecified","category":"ADVANCE STOCK","price":0.0,"stock":5},{"id":"advance-stock-unspecified-t3x","name":"T3x","model":"Unspecified","category":"ADVANCE STOCK","price":0.0,"stock":1},{"id":"advance-stock-unspecified-a13","name":"A13","model":"Unspecified","category":"ADVANCE STOCK","price":0.0,"stock":5},{"id":"advance-stock-unspecified-y200","name":"Y200","model":"Unspecified","category":"ADVANCE STOCK","price":0.0,"stock":1},{"id":"advance-stock-unspecified-c-55","name":"C-55","model":"Unspecified","category":"ADVANCE STOCK","price":0.0,"stock":6},{"id":"advance-stock-unspecified-c-51","name":"C-51","model":"Unspecified","category":"ADVANCE STOCK","price":0.0,"stock":3},{"id":"advance-stock-unspecified-a53-5g","name":"A53 5g","model":"Unspecified","category":"ADVANCE STOCK","price":0.0,"stock":1},{"id":"advance-stock-unspecified-a03-core","name":"A03 Core","model":"Unspecified","category":"ADVANCE STOCK","price":0.0,"stock":2},{"id":"advance-stock-unspecified-a14-5g","name":"A14 5G","model":"Unspecified","category":"ADVANCE STOCK","price":0.0,"stock":3},{"id":"advance-stock-unspecified-spark-go3","name":"Spark GO3","model":"Unspecified","category":"ADVANCE STOCK","price":0.0,"stock":3},{"id":"advance-stock-unspecified-kn8","name":"kn8","model":"Unspecified","category":"ADVANCE STOCK","price":0.0,"stock":2},{"id":"advance-stock-unspecified-a1-new","name":"A1 New","model":"Unspecified","category":"ADVANCE STOCK","price":0.0,"stock":2},{"id":"advance-stock-unspecified-mi-15c","name":"MI 15c","model":"Unspecified","category":"ADVANCE STOCK","price":0.0,"stock":1},{"id":"advance-stock-unspecified-5k","name":"5K","model":"Unspecified","category":"ADVANCE STOCK","price":0.0,"stock":2},{"id":"advance-stock-unspecified-spark-go1","name":"Spark GO1","model":"Unspecified","category":"ADVANCE STOCK","price":0.0,"stock":2},{"id":"advance-stock-unspecified-a05","name":"A05","model":"Unspecified","category":"ADVANCE STOCK","price":0.0,"stock":3},{"id":"advance-stock-unspecified-moto-e13","name":"Moto E13","model":"Unspecified","category":"ADVANCE STOCK","price":0.0,"stock":2},{"id":"advance-stock-unspecified-y200-300-400","name":"y200,300,400","model":"Unspecified","category":"ADVANCE STOCK","price":0.0,"stock":3},{"id":"advance-stock-unspecified-p4-5g","name":"P4 5G","model":"Unspecified","category":"ADVANCE STOCK","price":0.0,"stock":2},{"id":"advance-stock-unspecified-re-12f-k12x","name":"Re 12F  + K12X","model":"Unspecified","category":"ADVANCE STOCK","price":0.0,"stock":1},{"id":"advance-stock-unspecified-sm-a13-23","name":"sm-a13/23/","model":"Unspecified","category":"ADVANCE STOCK","price":0.0,"stock":5},{"id":"advance-stock-unspecified-y29s","name":"Y29s","model":"Unspecified","category":"ADVANCE STOCK","price":0.0,"stock":3},{"id":"advance-stock-unspecified-y100","name":"y100","model":"Unspecified","category":"ADVANCE STOCK","price":0.0,"stock":5},{"id":"advance-stock-unspecified-t4x","name":"T4X","model":"Unspecified","category":"ADVANCE STOCK","price":0.0,"stock":4},{"id":"advance-stock-unspecified-c71","name":"C71","model":"Unspecified","category":"ADVANCE STOCK","price":0.0,"stock":0},{"id":"advance-stock-unspecified-a5-new","name":"A5 New","model":"Unspecified","category":"ADVANCE STOCK","price":0.0,"stock":5},{"id":"advance-stock-unspecified-g13","name":"G13","model":"Unspecified","category":"ADVANCE STOCK","price":0.0,"stock":3},{"id":"advance-stock-unspecified-x680","name":"X680","model":"Unspecified","category":"ADVANCE STOCK","price":0.0,"stock":3},{"id":"advance-stock-unspecified-t5x","name":"T5X","model":"Unspecified","category":"ADVANCE STOCK","price":0.0,"stock":1},{"id":"advance-stock-unspecified-lc7","name":"LC7","model":"Unspecified","category":"ADVANCE STOCK","price":0.0,"stock":1},{"id":"advance-stock-unspecified-y20","name":"Y20","model":"Unspecified","category":"ADVANCE STOCK","price":0.0,"stock":10},{"id":"advance-stock-unspecified-t1","name":"T1","model":"Unspecified","category":"ADVANCE STOCK","price":0.0,"stock":19},{"id":"advance-stock-unspecified-c53","name":"C53","model":"Unspecified","category":"ADVANCE STOCK","price":0.0,"stock":10},{"id":"advance-stock-unspecified-y12","name":"Y12","model":"Unspecified","category":"ADVANCE STOCK","price":0.0,"stock":10},{"id":"advance-stock-unspecified-c55","name":"C55","model":"Unspecified","category":"ADVANCE STOCK","price":0.0,"stock":14},{"id":"advance-stock-unspecified-a57-c11","name":"A57/ C11","model":"Unspecified","category":"ADVANCE STOCK","price":0.0,"stock":10},{"id":"frame-mi-box-1","name":"Box 1","model":"MI","category":"FRAME","price":0.0,"stock":0},{"id":"frame-mi-box-2","name":"Box 2","model":"MI","category":"FRAME","price":0.0,"stock":0},{"id":"frame-mi-box-3","name":"Box 3","model":"MI","category":"FRAME","price":0.0,"stock":0},{"id":"frame-mi-box-4","name":"Box 4","model":"MI","category":"FRAME","price":0.0,"stock":0},{"id":"frame-mi-box-5","name":"Box 5","model":"MI","category":"FRAME","price":0.0,"stock":0},{"id":"frame-mi-box-6","name":"Box 6","model":"MI","category":"FRAME","price":0.0,"stock":0},{"id":"frame-mi-box-7","name":"Box 7","model":"MI","category":"FRAME","price":0.0,"stock":0},{"id":"frame-mi-box-8","name":"Box 8","model":"MI","category":"FRAME","price":0.0,"stock":0},{"id":"frame-mi-box-9","name":"Box 9","model":"MI","category":"FRAME","price":0.0,"stock":0},{"id":"frame-mi-box-10","name":"Box 10","model":"MI","category":"FRAME","price":0.0,"stock":0},{"id":"frame-vivo-box-1","name":"Box 1","model":"Vivo","category":"FRAME","price":0.0,"stock":0},{"id":"frame-vivo-box-2","name":"Box 2","model":"Vivo","category":"FRAME","price":0.0,"stock":0},{"id":"frame-vivo-box-3","name":"Box 3","model":"Vivo","category":"FRAME","price":0.0,"stock":0},{"id":"frame-vivo-box-4","name":"Box 4","model":"Vivo","category":"FRAME","price":0.0,"stock":0},{"id":"frame-vivo-box-5","name":"Box 5","model":"Vivo","category":"FRAME","price":0.0,"stock":0},{"id":"frame-vivo-box-6","name":"Box 6","model":"Vivo","category":"FRAME","price":0.0,"stock":0},{"id":"frame-vivo-box-7","name":"Box 7","model":"Vivo","category":"FRAME","price":0.0,"stock":0},{"id":"frame-vivo-l","name":"l","model":"Vivo","category":"FRAME","price":0.0,"stock":0},{"id":"frame-vivo-pl","name":"pl","model":"Vivo","category":"FRAME","price":0.0,"stock":0},{"id":"frame-vivo-ll","name":"ll","model":"Vivo","category":"FRAME","price":0.0,"stock":0},{"id":"frame-vivo-box-8","name":"Box 8","model":"Vivo","category":"FRAME","price":0.0,"stock":0},{"id":"frame-vivo-box-9","name":"Box 9","model":"Vivo","category":"FRAME","price":0.0,"stock":0},{"id":"frame-vivo-box-10","name":"Box 10","model":"Vivo","category":"FRAME","price":0.0,"stock":0},{"id":"frame-oppo-box-1","name":"Box 1","model":"Oppo","category":"FRAME","price":0.0,"stock":0},{"id":"frame-oppo-box-2","name":"Box 2","model":"Oppo","category":"FRAME","price":0.0,"stock":0},{"id":"frame-oppo-box-3","name":"Box 3","model":"Oppo","category":"FRAME","price":0.0,"stock":0},{"id":"frame-oppo-box-4","name":"Box 4","model":"Oppo","category":"FRAME","price":0.0,"stock":0},{"id":"frame-oppo-box-5","name":"Box 5","model":"Oppo","category":"FRAME","price":0.0,"stock":0},{"id":"frame-oppo-box-6","name":"Box 6","model":"Oppo","category":"FRAME","price":0.0,"stock":0},{"id":"frame-oppo-box-7","name":"Box 7","model":"Oppo","category":"FRAME","price":0.0,"stock":0},{"id":"frame-oppo-box-8","name":"Box 8","model":"Oppo","category":"FRAME","price":0.0,"stock":0},{"id":"frame-oppo-reno-z2","name":"reno z2","model":"Oppo","category":"FRAME","price":0.0,"stock":0},{"id":"frame-oppo-box-9","name":"Box 9","model":"Oppo","category":"FRAME","price":0.0,"stock":0},{"id":"frame-oppo-box-10","name":"Box 10","model":"Oppo","category":"FRAME","price":0.0,"stock":0},{"id":"frame-realme-box-1","name":"Box 1","model":"Realme","category":"FRAME","price":0.0,"stock":0},{"id":"frame-realme-box-2","name":"Box 2","model":"Realme","category":"FRAME","price":0.0,"stock":0},{"id":"frame-realme-box-3","name":"Box 3","model":"Realme","category":"FRAME","price":0.0,"stock":0},{"id":"frame-realme-box-4","name":"Box 4","model":"Realme","category":"FRAME","price":0.0,"stock":0},{"id":"frame-realme-box-5","name":"Box 5","model":"Realme","category":"FRAME","price":0.0,"stock":0},{"id":"frame-realme-box-6","name":"Box 6","model":"Realme","category":"FRAME","price":0.0,"stock":0},{"id":"frame-realme-16-pro","name":"16 PRO","model":"Realme","category":"FRAME","price":0.0,"stock":0},{"id":"frame-realme-box-7","name":"Box 7","model":"Realme","category":"FRAME","price":0.0,"stock":0},{"id":"frame-realme-box-8","name":"Box 8","model":"Realme","category":"FRAME","price":0.0,"stock":0},{"id":"frame-realme-box-9","name":"Box 9","model":"Realme","category":"FRAME","price":0.0,"stock":0},{"id":"frame-realme-box-10","name":"Box 10","model":"Realme","category":"FRAME","price":0.0,"stock":0},{"id":"frame-samsung-box-1","name":"Box 1","model":"Samsung","category":"FRAME","price":0.0,"stock":0},{"id":"frame-samsung-box-2","name":"Box 2","model":"Samsung","category":"FRAME","price":0.0,"stock":0},{"id":"frame-samsung-a51","name":"A51","model":"Samsung","category":"FRAME","price":0.0,"stock":0},{"id":"frame-samsung-box-3","name":"Box 3","model":"Samsung","category":"FRAME","price":0.0,"stock":0},{"id":"frame-samsung-box-4","name":"Box 4","model":"Samsung","category":"FRAME","price":0.0,"stock":0},{"id":"frame-samsung-box-5","name":"Box 5","model":"Samsung","category":"FRAME","price":0.0,"stock":0},{"id":"frame-samsung-box-6","name":"Box 6","model":"Samsung","category":"FRAME","price":0.0,"stock":0},{"id":"frame-samsung-box-7","name":"Box 7","model":"Samsung","category":"FRAME","price":0.0,"stock":0},{"id":"frame-samsung-box-8","name":"Box 8","model":"Samsung","category":"FRAME","price":0.0,"stock":0},{"id":"frame-samsung-box-9","name":"Box 9","model":"Samsung","category":"FRAME","price":0.0,"stock":0},{"id":"frame-samsung-box-10","name":"Box 10","model":"Samsung","category":"FRAME","price":0.0,"stock":0},{"id":"frame-techno-infix-box-1","name":"Box 1","model":"Techno Infix","category":"FRAME","price":0.0,"stock":0},{"id":"frame-techno-infix-km4-sp-go-2","name":"km4 sp go 2","model":"Techno Infix","category":"FRAME","price":0.0,"stock":0},{"id":"frame-techno-infix-box-2","name":"Box 2","model":"Techno Infix","category":"FRAME","price":0.0,"stock":0},{"id":"frame-techno-infix-box-3","name":"Box 3","model":"Techno Infix","category":"FRAME","price":0.0,"stock":0},{"id":"frame-techno-infix-box-4","name":"Box 4","model":"Techno Infix","category":"FRAME","price":0.0,"stock":0},{"id":"frame-techno-infix-box-7","name":"Box 7","model":"Techno Infix","category":"FRAME","price":0.0,"stock":0},{"id":"frame-techno-infix-box-8","name":"Box 8","model":"Techno Infix","category":"FRAME","price":0.0,"stock":0},{"id":"frame-techno-infix-box-9","name":"Box 9","model":"Techno Infix","category":"FRAME","price":0.0,"stock":0},{"id":"frame-techno-infix-box-10","name":"Box 10","model":"Techno Infix","category":"FRAME","price":0.0,"stock":0},{"id":"frame-tecno-x6811-box-1-4","name":"Box 1+4","model":"TECNO X6811","category":"FRAME","price":0.0,"stock":0},{"id":"frame-tecno-x6811-box-2-5","name":"Box 2+5","model":"TECNO X6811","category":"FRAME","price":0.0,"stock":0},{"id":"frame-tecno-x6811-box-3-6","name":"Box 3+6","model":"TECNO X6811","category":"FRAME","price":0.0,"stock":0},{"id":"frame-tecno-x6811-box-4","name":"Box 4","model":"TECNO X6811","category":"FRAME","price":0.0,"stock":0},{"id":"frame-tecno-x65xx-box-1","name":"Box 1","model":"TECNO X65XX","category":"FRAME","price":0.0,"stock":0},{"id":"frame-tecno-x65xx-box-2","name":"Box 2","model":"TECNO X65XX","category":"FRAME","price":0.0,"stock":0},{"id":"frame-tecno-x65xx-box-3","name":"Box 3","model":"TECNO X65XX","category":"FRAME","price":0.0,"stock":0},{"id":"frame-tecno-x65xx-box-4","name":"Box 4","model":"TECNO X65XX","category":"FRAME","price":0.0,"stock":0},{"id":"frame-tecno-x67xx-box-1","name":"Box 1","model":"TECNO X67XX","category":"FRAME","price":0.0,"stock":0},{"id":"frame-tecno-x67xx-box-2","name":"Box 2","model":"TECNO X67XX","category":"FRAME","price":0.0,"stock":0},{"id":"frame-tecno-x67xx-box-3","name":"Box 3","model":"TECNO X67XX","category":"FRAME","price":0.0,"stock":0},{"id":"frame-tecno-x67xx-box-4","name":"Box 4","model":"TECNO X67XX","category":"FRAME","price":0.0,"stock":0},{"id":"frame-tecno-x65x-box-1","name":"Box 1","model":"TECNO X65X","category":"FRAME","price":0.0,"stock":0},{"id":"frame-tecno-x65x-box-2","name":"Box 2","model":"TECNO X65X","category":"FRAME","price":0.0,"stock":0},{"id":"frame-tecno-x65x-box-3","name":"Box 3","model":"TECNO X65X","category":"FRAME","price":0.0,"stock":0},{"id":"frame-tecno-x65x-box-4","name":"Box 4","model":"TECNO X65X","category":"FRAME","price":0.0,"stock":0},{"id":"frame-tecno-x66x-box-1","name":"Box 1","model":"TECNO X66X","category":"FRAME","price":0.0,"stock":0},{"id":"frame-tecno-x66x-box-2","name":"Box 2","model":"TECNO X66X","category":"FRAME","price":0.0,"stock":0},{"id":"frame-tecno-x66x-box-3","name":"Box 3","model":"TECNO X66X","category":"FRAME","price":0.0,"stock":0},{"id":"frame-tecno-x66x-box-4","name":"Box 4","model":"TECNO X66X","category":"FRAME","price":0.0,"stock":0},{"id":"frame-tecnon-x67x-box-1","name":"Box 1","model":"TECNON X67X","category":"FRAME","price":0.0,"stock":0},{"id":"frame-tecnon-x67x-box-2","name":"Box 2","model":"TECNON X67X","category":"FRAME","price":0.0,"stock":0},{"id":"frame-tecnon-x67x-box-3","name":"Box 3","model":"TECNON X67X","category":"FRAME","price":0.0,"stock":0},{"id":"frame-tecnon-x67x-box-4","name":"Box 4","model":"TECNON X67X","category":"FRAME","price":0.0,"stock":0},{"id":"frame-tecno-x68x-box-1","name":"Box 1","model":"TECNO X68X","category":"FRAME","price":0.0,"stock":0},{"id":"frame-tecno-x68x-spark-3-kb7j","name":"spark 3 kb7j","model":"TECNO X68X","category":"FRAME","price":0.0,"stock":0},{"id":"frame-tecno-x68x-box-2","name":"Box 2","model":"TECNO X68X","category":"FRAME","price":0.0,"stock":0},{"id":"frame-tecno-x68x-box-3","name":"Box 3","model":"TECNO X68X","category":"FRAME","price":0.0,"stock":0},{"id":"frame-tecno-x68x-box-4","name":"Box 4","model":"TECNO X68X","category":"FRAME","price":0.0,"stock":0},{"id":"frame-techno-x69x-box-1","name":"Box 1","model":"Techno X69X","category":"FRAME","price":0.0,"stock":0},{"id":"frame-techno-x69x-box-2","name":"Box 2","model":"Techno X69X","category":"FRAME","price":0.0,"stock":0},{"id":"frame-techno-x69x-box-3","name":"Box 3","model":"Techno X69X","category":"FRAME","price":0.0,"stock":0},{"id":"frame-techno-x69x-box-4","name":"Box 4","model":"Techno X69X","category":"FRAME","price":0.0,"stock":0},{"id":"back-panel-mi-box-1","name":"Box 1","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-poco-m6-plus-5g","name":"poco m6 plus 5g","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-note-10-4g","name":"note 10 4g","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-poco-c85x","name":"poco c85x","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-box-1","name":"Box 1","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-f21-pro-5g","name":"f21 pro 5g","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-a-5-5g","name":"A 5 5g","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-t1-5g","name":"t1 5g","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-box-18","name":"Box 18","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-oppo-box-1","name":"Box 1","model":"Oppo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-oppo-a-58-4g","name":"A 58 4g","model":"Oppo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-oppo-a-79","name":"A 79","model":"Oppo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-oppo-reno-z2","name":"reno z2","model":"Oppo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-oppo-oppo-f21-pro","name":"oppo F21-PRO","model":"Oppo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-oppo-box-18","name":"Box 18","model":"Oppo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-box-1","name":"Box 1","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-11-pro-5g","name":"11 pro 5g","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-11-5g","name":"11 5g","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-ralme-c31","name":"ralme c31","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-box-18","name":"Box 18","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-box-1","name":"Box 1","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-box-18","name":"Box 18","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-one-plus-box-1","name":"Box 1","model":"One Plus","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-one-plus-1-3","name":"1+3","model":"One Plus","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-one-plus-nord-2","name":"nord 2","model":"One Plus","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-one-plus-ce2","name":"CE2","model":"One Plus","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-one-plus-one-plus-nord","name":"one plus nord","model":"One Plus","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-one-plus-1-plus-9-pro","name":"1 plus 9 pro","model":"One Plus","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-one-plus-1-4","name":"1+4","model":"One Plus","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-one-plus-nord-3","name":"nord 3","model":"One Plus","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-one-plus-ce3","name":"CE3","model":"One Plus","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-one-plus-1-5","name":"1+5","model":"One Plus","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-one-plus-nord-4","name":"nord 4","model":"One Plus","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-one-plus-ce4","name":"CE4","model":"One Plus","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-one-plus-nord-5","name":"nord 5","model":"One Plus","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-one-plus-ce5","name":"CE5","model":"One Plus","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-one-plus-nord-6","name":"nord 6","model":"One Plus","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-one-plus-ce6","name":"CE6","model":"One Plus","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-one-plus-nord-7","name":"nord 7","model":"One Plus","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-one-plus-ce7","name":"CE7","model":"One Plus","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-one-plus-nord-8","name":"nord 8","model":"One Plus","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-one-plus-ce8","name":"CE8","model":"One Plus","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-one-plus-nord-9","name":"nord 9","model":"One Plus","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-one-plus-ce9","name":"CE9","model":"One Plus","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-one-plus-nord-10","name":"nord 10","model":"One Plus","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-one-plus-ce10","name":"CE10","model":"One Plus","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-one-plus-nord-11","name":"nord 11","model":"One Plus","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-one-plus-ce11","name":"CE11","model":"One Plus","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-one-plus-nord-12","name":"nord 12","model":"One Plus","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-one-plus-ce12","name":"CE12","model":"One Plus","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-one-plus-nord-13","name":"nord 13","model":"One Plus","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-one-plus-ce13","name":"CE13","model":"One Plus","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-one-plus-nord-14","name":"nord 14","model":"One Plus","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-one-plus-ce14","name":"CE14","model":"One Plus","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-one-plus-1-19","name":"1+19","model":"One Plus","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-one-plus-box-18","name":"Box 18","model":"One Plus","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-apple-box-1","name":"Box 1","model":"Apple","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-apple-iphone-11","name":"iphone 11","model":"Apple","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-apple-box-18","name":"Box 18","model":"Apple","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-honor-box-1","name":"Box 1","model":"Honor","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-honor-box-18","name":"Box 18","model":"Honor","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-box-19","name":"Box 19","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"folder-mi-note-10-5g","name":"NOTE 10 [5G]","model":"MI","category":"FOLDER","price":0.0,"stock":0},{"id":"folder-mi-mi-6a-b-w","name":"Mi 6A.   B/w","model":"MI","category":"FOLDER","price":0.0,"stock":0},{"id":"folder-mi-mi-y2","name":"mi y2","model":"MI","category":"FOLDER","price":0.0,"stock":0},{"id":"folder-vivo-v11-pro-oled","name":"V11 PRO OLED","model":"Vivo","category":"FOLDER","price":0.0,"stock":0},{"id":"folder-techno-infinix-kg6","name":"KG6","model":"Techno\\Infinix","category":"FOLDER","price":0.0,"stock":0},{"id":"folder-one-plus-one","name":"one","model":"One plus","category":"FOLDER","price":0.0,"stock":0},{"id":"back-cover-realme-rm-8-5g","name":"Rm-8 5G","model":"Realme","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-realme-p4-pro","name":"p4 pro","model":"Realme","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-realme-oppo-a6x-a6","name":"oppo a6x /a6","model":"Realme","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-realme-realme-14x","name":"realme 14x","model":"Realme","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-realme-c55","name":"c55","model":"Realme","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-realme-c63","name":"c63","model":"Realme","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-realme-nrz100-lite","name":"nrz100 lite","model":"Realme","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-realme-realme-11x","name":"realme 11x","model":"Realme","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-realme-c85","name":"c85","model":"Realme","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-realme-rm15x-5g","name":"RM15X 5g","model":"Realme","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-realme-rl12-5g","name":"RL12 5G","model":"Realme","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-realme-op-a6x-01","name":"op A6x [01]","model":"Realme","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-realme-c67","name":"c67","model":"Realme","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-realme-op-a15","name":"op a15","model":"Realme","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-realme-a3s","name":"a3s","model":"Realme","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-realme-a18","name":"a18","model":"Realme","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-realme-a5x-5g","name":"a5x 5g","model":"Realme","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-realme-rl-12x","name":"Rl 12x","model":"Realme","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-realme-a16","name":"a16","model":"Realme","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-realme-f27pro","name":"f27pro+","model":"Realme","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-realme-a17","name":"a17","model":"Realme","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-realme-op-a53","name":"op A53","model":"Realme","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-realme-a5s","name":"a5s","model":"Realme","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-realme-a3x-5g","name":"a3x 5g","model":"Realme","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-realme-rl-12pro","name":"Rl-12pro","model":"Realme","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-realme-rl-16-5g","name":"Rl-16 5g","model":"Realme","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-realme-a3-5g","name":"a3 5G","model":"Realme","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-realme-n53-c53","name":"n53/c53","model":"Realme","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-realme-c20","name":"c20","model":"Realme","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-realme-a16-a16k","name":"a16/a16k","model":"Realme","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-realme-rm-14c","name":"RM 14C","model":"Realme","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-realme-8i","name":"8i","model":"Realme","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-realme-f31","name":"F31","model":"Realme","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-realme-k13-turbo","name":"K13 turbo","model":"Realme","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-realme-k13x","name":"k13x","model":"Realme","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-realme-f31-pro","name":"F31 Pro","model":"Realme","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-realme-14-5g","name":"14 5G","model":"Realme","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-realme-rm-15-4-5-g","name":"RM 15 4/5 G","model":"Realme","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-realme-o-a6-pro","name":"O-A6 Pro","model":"Realme","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-realme-rl-p4-per","name":"rl p4 per","model":"Realme","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-realme-rl-p4-5g","name":"rl p4 5g","model":"Realme","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-realme-rl-14-14t","name":"rl-14/14t","model":"Realme","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-realme-rl-16pro","name":"rl-16pro","model":"Realme","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-realme-rl-13","name":"rl-13+","model":"Realme","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-realme-rl-15-5g","name":"rl-15 5g","model":"Realme","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-realme-c30-30s","name":"c30/30s","model":"Realme","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-realme-op-f33pro-5g","name":"op-f33pro 5g","model":"Realme","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-realme-p4x5g","name":"p4x5G","model":"Realme","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-realme-f3315g","name":"f3315g","model":"Realme","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-realme-p4power","name":"p4power","model":"Realme","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-realme-p4lite","name":"p4lite","model":"Realme","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-realme-oppo-a53-2020","name":"oppo. a53 2020","model":"Realme","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-realme-f31pro","name":"f31pro","model":"Realme","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-realme-p4pro","name":"p4pro","model":"Realme","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-realme-5i","name":"5i","model":"Realme","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-realme-a54","name":"A54","model":"Realme","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-realme-a6c-01","name":"A6c[01]","model":"Realme","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-realme-a79","name":"A79","model":"Realme","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-realme-realme12x-02","name":"realme12x[02]","model":"Realme","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-realme-rlm-c100x-5g","name":"rlm c100x)5g)","model":"Realme","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-realme-rlm-c75-01","name":"rlm c75[01]","model":"Realme","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-realme-rlmp4x-5g-02","name":"rlmp4x (5g)[02]","model":"Realme","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-realme-a3-01","name":"A3× [01]","model":"Realme","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-realme-a79-02","name":"A79 [02]","model":"Realme","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-realme-oppo-a17k-2","name":"oppo a17k[2]","model":"Realme","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-realme-oppo-ki4x-4","name":"oppo ki4x[4]","model":"Realme","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-realme-oppo-a6-pro","name":"oppo a6 pro","model":"Realme","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-realme-oppo-k13x","name":"oppo k13x","model":"Realme","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-realme-oppo-a6x","name":"oppo a6x","model":"Realme","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-realme-oppo-a3x-2","name":"oppo a3x [2]","model":"Realme","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-realme-realme-12x","name":"realme 12x","model":"Realme","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-realme-relm-n53-2pcs","name":"relm n53 2pcs","model":"Realme","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-realme-relm-14x","name":"relm 14x","model":"Realme","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-realme-rm-9c","name":"rm 9c","model":"Realme","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-realme-realme-c85-3","name":"realme c85 [3]","model":"Realme","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-realme-realme-12x-2","name":"realme 12x [2]","model":"Realme","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-redmi-mi-mi-13c","name":"mi 13c","model":"Redmi mi","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-redmi-mi-mi-15a","name":"mi 15a","model":"Redmi mi","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-redmi-mi-mi-a5-4g","name":"mi a5 4g","model":"Redmi mi","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-redmi-mi-mi-6a","name":"mi 6a","model":"Redmi mi","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-redmi-mi-mi-14c","name":"mi 14c","model":"Redmi mi","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-redmi-mi-mi-9a","name":"mi 9a","model":"Redmi mi","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-redmi-mi-mi-a4","name":"mi a4","model":"Redmi mi","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-redmi-mi-mi-12c","name":"mi 12c","model":"Redmi mi","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-redmi-mi-pc-c85-c85x","name":"pc c85/c85x","model":"Redmi mi","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-redmi-mi-mi-15c-5g","name":"mi 15C 5G","model":"Redmi mi","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-redmi-mi-12-5g-4g","name":"12 5g 4g","model":"Redmi mi","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-redmi-mi-mi-15","name":"mi 15","model":"Redmi mi","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-redmi-mi-a07","name":"a07","model":"Redmi mi","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-redmi-mi-mi-note-15-pro","name":"mi note 15 Pro","model":"Redmi mi","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-redmi-mi-a7-pro","name":"A7 Pro","model":"Redmi mi","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-redmi-mi-note15-5g","name":"note15 5g","model":"Redmi mi","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-redmi-mi-11-prime","name":"11 Prime","model":"Redmi mi","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-redmi-mi-rdm-a7","name":"rdm A7","model":"Redmi mi","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-redmi-mi-14c-a4-5g","name":"14C/A4 5G","model":"Redmi mi","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-redmi-mi-mi-8a","name":"mi 8a","model":"Redmi mi","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-redmi-mi-pc-f7-5g","name":"pc F7 5G","model":"Redmi mi","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-redmi-mi-mi-16-5g","name":"mi 16 5G","model":"Redmi mi","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-redmi-mi-mi-note-11-4g","name":"mi note 11-4g","model":"Redmi mi","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-redmi-mi-redmi-7","name":"redmi 7","model":"Redmi mi","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-redmi-mi-a7pro-5g","name":"A7pro 5g","model":"Redmi mi","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-redmi-mi-not9pro","name":"not9pro.","model":"Redmi mi","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-redmi-mi-redmi-a5-02","name":"redmi A5 [02]","model":"Redmi mi","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-redmi-mi-not124g","name":"not124g","model":"Redmi mi","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-redmi-mi-not-9","name":"not. 9","model":"Redmi mi","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-redmi-mi-redmi-9-9prime","name":"redmi 9 /9prime","model":"Redmi mi","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-redmi-mi-mi-a7","name":"mi A7","model":"Redmi mi","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-redmi-mi-note-17-5g","name":"note 17 5g","model":"Redmi mi","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-redmi-mi-note-9s","name":"note 9s","model":"Redmi mi","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-redmi-mi-a7","name":"A7","model":"Redmi mi","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-redmi-mi-15a-5g-04","name":"15A 5g [04]","model":"Redmi mi","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-redmi-mi-note15pro-01","name":"note15pro+[01]","model":"Redmi mi","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-redmi-mi-note-9s-03","name":"note 9s [03]","model":"Redmi mi","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-redmi-mi-15a-5g-02","name":"15A 5g [02]","model":"Redmi mi","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-redmi-mi-note175g-03","name":"note175g [03]","model":"Redmi mi","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-redmi-mi-14c-02","name":"14C [02]","model":"Redmi mi","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-redmi-mi-12c-03","name":"12C [03]","model":"Redmi mi","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-redmi-mi-10c-02","name":"10C [02]","model":"Redmi mi","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-redmi-mi-9c-04","name":"9C [04]","model":"Redmi mi","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-redmi-mi-15-a-02","name":"15 A [02]","model":"Redmi mi","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-redmi-mi-13c-01","name":"13C [01]","model":"Redmi mi","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-redmi-mi-poco-c85x","name":"poco c85x","model":"Redmi mi","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-redmi-mi-poco-m8","name":"poco m8","model":"Redmi mi","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-redmi-mi-10c","name":"10c","model":"Redmi mi","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-redmi-mi-redmi-13c","name":"redmi 13c","model":"Redmi mi","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-redmi-mi-mi-note-6pro","name":"mi note 6pro","model":"Redmi mi","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-redmi-mi-mi8","name":"mi8","model":"Redmi mi","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-redmi-mi-mia7-pro-2pc","name":"miA7 pro 2pc","model":"Redmi mi","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-redmi-mi-redmi-15c","name":"Redmi 15c","model":"Redmi mi","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-redmi-mi-redmin8","name":"redmin8","model":"Redmi mi","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-redmi-mi-redmi-14c","name":"redmi 14c","model":"Redmi mi","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-redmi-mi-redmi-15a-4","name":"redmi 15A [4]","model":"Redmi mi","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-redmi-mi-redmi-13c-2","name":"redmi 13c [2]","model":"Redmi mi","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-redmi-mi-11-prime-4g","name":"11 prime 4g","model":"Redmi mi","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-redmi-mi-redmi-15","name":"redmi 15","model":"Redmi mi","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-vivo-y19e","name":"y19e","model":"vivo","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-vivo-y51-pro","name":"y51 pro","model":"vivo","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-vivo-y22","name":"y22","model":"vivo","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-vivo-y04","name":"y04","model":"vivo","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-vivo-y16-02","name":"y16 [02]","model":"vivo","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-vivo-y05-11","name":"y05/11","model":"vivo","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-vivo-y03-y28","name":"y03/y28","model":"vivo","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-vivo-v20-y73","name":"v20/y73","model":"vivo","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-vivo-y91i","name":"y91i","model":"vivo","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-vivo-y21","name":"y21","model":"vivo","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-vivo-y15s","name":"y15s","model":"vivo","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-vivo-y20","name":"y20","model":"vivo","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-vivo-t2-pro","name":"t2 pro","model":"vivo","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-vivo-vi-y21-5g","name":"vi-y21 5g","model":"vivo","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-vivo-vi-t5pro","name":"vi t5pro","model":"vivo","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-vivo-vi-t4x-y31pro","name":"vi t4x/y31pro","model":"vivo","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-vivo-y91-y93-y95","name":"Y91/Y93/Y95","model":"vivo","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-vivo-y11-5g-y21-5g","name":"Y11 5G/Y21 5G","model":"vivo","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-vivo-vivo-y03","name":"vivo y03","model":"vivo","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-vivo-y19-5g-02","name":"y19 5G [02]","model":"vivo","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-vivo-y31-pro-5g","name":"Y31 pro 5G","model":"vivo","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-vivo-y17s-02","name":"Y17s [02[","model":"vivo","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-vivo-v40-5g-s19-pr","name":"V40 5G/S19 pr","model":"vivo","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-vivo-t5-pro-01","name":"T5 Pro [01]","model":"vivo","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-vivo-vi-y500","name":"vi-y500","model":"vivo","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-vivo-t5x-y51pro-iqoo-z11x","name":"t5x y51pro iQOO z11x","model":"vivo","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-vivo-v70-5g","name":"v70 5g","model":"vivo","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-vivo-y38","name":"y38","model":"vivo","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-vivo-x200fe","name":"x200fe","model":"vivo","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-vivo-y155g","name":"y155g","model":"vivo","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-vivo-y5005g","name":"y5005g","model":"vivo","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-vivo-t2pro","name":"t2pro","model":"vivo","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-vivo-s1","name":"s1","model":"vivo","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-vivo-t5e-5g","name":"t5e(5g)","model":"vivo","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-vivo-t4x-01","name":"t4x[01[","model":"vivo","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-vivo-y12-02","name":"y12 [02]","model":"vivo","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-vivo-v70-01","name":"v70 [01[","model":"vivo","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-vivo-v29e-01","name":"v29e [01]","model":"vivo","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-vivo-s2-01","name":"s2 [01]","model":"vivo","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-vivo-y39-5g-02","name":"y39 5g [02]","model":"vivo","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-vivo-t5e-5g-02","name":"T5e 5g [02]","model":"vivo","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-vivo-y29-01","name":"y29 [01]","model":"vivo","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-vivo-y29-5g-02","name":"y29 5g [02]","model":"vivo","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-vivo-y-31-pro-01","name":"y 31 pro [01]","model":"vivo","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-vivo-vivo-y29-4g-2-pcs","name":"vivo y29 4g 2 pcs","model":"vivo","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-vivo-vivo-y19","name":"vivo y19","model":"vivo","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-vivo-vivo-t5x","name":"vivo t5x","model":"vivo","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-vivo-vivo-y11-5g","name":"vivo y11 5g","model":"vivo","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-vivo-y21-2","name":"y21 [2]","model":"vivo","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-vivo-y16-3","name":"y16[3]","model":"vivo","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-vivo-t5e-2","name":"t5e [2]","model":"vivo","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-vivo-y11-5g-2","name":"y11 5g [2]","model":"vivo","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-vivo-y29","name":"y29","model":"vivo","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-vivo-t5-pro","name":"t5 pro","model":"vivo","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-vivo-yo3-2","name":"yo3[2]","model":"vivo","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-samsung-a26","name":"A26","model":"Samsung","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-samsung-a12-m12","name":"A12/M12","model":"Samsung","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-samsung-a37-5g","name":"A37 5G","model":"Samsung","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-samsung-a23-5g","name":"A23 5G","model":"Samsung","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-samsung-a12-5g","name":"A12 5G","model":"Samsung","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-samsung-a17-a26-5g","name":"A17/A26 5G","model":"Samsung","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-samsung-sm-a06-5g","name":"SM A06-5G","model":"Samsung","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-samsung-sm-a07-5g","name":"SM A07-5G","model":"Samsung","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-samsung-sm-m04","name":"SM m04","model":"Samsung","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-samsung-a134g-m325g","name":"a134g/m325g","model":"Samsung","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-samsung-a164g","name":"A164g","model":"Samsung","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-samsung-m04","name":"m04","model":"Samsung","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-samsung-f70-e-m07","name":"f70 e./ m07","model":"Samsung","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-samsung-a135g","name":"A135g","model":"Samsung","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-samsung-a05s","name":"A05s","model":"Samsung","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-samsung-a575g","name":"a575g","model":"Samsung","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-samsung-m145g","name":"m145g","model":"Samsung","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-samsung-a37","name":"A37","model":"Samsung","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-samsung-a17","name":"A17","model":"Samsung","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-samsung-a16-4-5-g","name":"A16 (4-5)g","model":"Samsung","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-samsung-a27-f70-pro-5g","name":"A27/F70 pro 5g","model":"Samsung","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-samsung-a13-5g","name":"A13 5g","model":"Samsung","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-samsung-a16-4-5g","name":"A16 (4-5g)","model":"Samsung","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-samsung-a07-4g","name":"A07 4g","model":"Samsung","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-samsung-ao3s-2","name":"Ao3s [2]","model":"Samsung","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-samsung-f70e-2","name":"f70e [2]","model":"Samsung","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-samsung-ff17e","name":"ff17e","model":"Samsung","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-samsung-a05-5g","name":"A05 5g","model":"Samsung","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-samsung-a15-5g-4g","name":"A15 5g.4g","model":"Samsung","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-samsung-f-70-pro-5g","name":"F 70 pro 5G","model":"Samsung","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-samsung-a17-5g-3","name":"A17 5g[3]","model":"Samsung","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-samsung-a16-5g-5","name":"A16 5g [5]","model":"Samsung","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-tecno-ts-go-2","name":"ts -Go 2","model":"tecno","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-tecno-go-3","name":"Go 3","model":"tecno","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-tecno-spark-go2","name":"Spark GO2","model":"tecno","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-tecno-go-1","name":"Go 1","model":"tecno","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-tecno-t-sp-go-2023","name":"T SP GO 2023","model":"tecno","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-tecno-go-25","name":"Go 25","model":"tecno","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-tecno-x657","name":"x657","model":"tecno","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-tecno-go2023","name":"go2023","model":"tecno","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-tecno-go-2","name":"go 2","model":"tecno","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-sm-f14-sm-m14","name":"sm-m14","model":"sm-f14","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-sm-f14-mi15","name":"mi15","model":"sm-f14","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-sm-f14-rl-11x","name":"rl-11x","model":"sm-f14","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-sm-f14-mi-c85","name":"mi-c85","model":"sm-f14","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-sm-f14-op-a57-new","name":"op-a57 new","model":"sm-f14","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-sm-f14-mi15c","name":"mi15c","model":"sm-f14","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-sm-f14-vi-y20","name":"vi-y20","model":"sm-f14","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-sm-f14-rl-c65","name":"Rl-c65","model":"sm-f14","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-sm-f14-vi-y21","name":"vi-y21","model":"sm-f14","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-sm-f14-mi-15a","name":"mi-15a","model":"sm-f14","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-sm-f14-mi-10t","name":"mi 10t","model":"sm-f14","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-sm-f14-tcn-go2024","name":"tcn-Go2024","model":"sm-f14","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-sm-f14-vi-y200","name":"vi-y200","model":"sm-f14","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-sm-f14-vi-y75","name":"vi-y75","model":"sm-f14","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-sm-f14-rl-14x","name":"rl-14x","model":"sm-f14","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-sm-f14-mi-note-9","name":"mi note 9","model":"sm-f14","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-sm-f14-mi-note-7","name":"mi note 7","model":"sm-f14","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-sm-f14-vi-y19s","name":"vi-y19s","model":"sm-f14","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-sm-f14-sm-a23","name":"sm-a23","model":"sm-f14","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-sm-f14-pc-c85x","name":"pc-c85x","model":"sm-f14","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-sm-f14-rl-12","name":"rl -12+","model":"sm-f14","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-sm-f14-mi-14","name":"mi 14","model":"sm-f14","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-sm-f14-mi-12-5g","name":"mi 12 5g","model":"sm-f14","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-sm-f14-sm-a14","name":"sm-a14","model":"sm-f14","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-sm-f14-sm-a17","name":"sm-a17","model":"sm-f14","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-sm-f14-vi-y19","name":"vi y19","model":"sm-f14","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-sm-f14-op-k13x","name":"op k13x","model":"sm-f14","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-sm-f14-mi-13c","name":"mi 13c","model":"sm-f14","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-sm-f14-poco-c85x","name":"poco c85x","model":"sm-f14","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-sm-f14-sm-a13-4g-32","name":"SM a13-4g/32","model":"sm-f14","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-sm-f14-mi-8","name":"mi -8","model":"sm-f14","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-sm-f14-y22","name":"y22","model":"sm-f14","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-iphone-ip11","name":"ip11","model":"iPhone","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-iphone-ip13-2","name":"ip13[2]","model":"iPhone","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-iphone-ip-6g","name":"ip 6G","model":"iPhone","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-iphone-ip-14","name":"ip 14","model":"iPhone","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-iphone-ip-15-2","name":"ip 15[2]","model":"iPhone","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-iphone-ip-18-pro","name":"ip 18 pro","model":"iPhone","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-nothing-phone-4-pro","name":"phone 4 pro","model":"Nothing","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-nothing-4a","name":"4A","model":"Nothing","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-nothing-4a-pro","name":"4A Pro","model":"Nothing","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-nothing-phone-4-apro","name":"phone 4 Apro","model":"Nothing","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-nothing-3alite","name":"3Alite","model":"Nothing","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-moto-g96-g85","name":"G96/G85","model":"Moto","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-moto-g67power","name":"G67Power","model":"Moto","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-moto-g34-g45","name":"G34/G45","model":"Moto","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-moto-edge-70-pro","name":"EDGE 70 Pro","model":"Moto","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-moto-edg-50-fus","name":"EDG 50 FUS","model":"Moto","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-moto-g67","name":"G67","model":"Moto","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-moto-g34","name":"G34","model":"Moto","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-moto-moto-g85-2pcs","name":"moto g85 2pcs","model":"Moto","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-moto-moto-edge-60-fusion","name":"moto edge 60 fusion","model":"Moto","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-infinix-note-50x","name":"Note 50x","model":"Infinix","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-infinix-hot-50","name":"Hot 50","model":"Infinix","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-infinix-pova-slim","name":"pova slim","model":"Infinix","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-infinix-sp-go2020","name":"sp go2020","model":"Infinix","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-infinix-note50s-5g-01","name":"note50s(5g)[01]","model":"Infinix","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-tecno-spark-50-5g","name":"Spark 50 5G","model":"Tecno","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-tecno-spark-8","name":"Spark 8","model":"Tecno","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-one-pluss-1-nord-ce6","name":"1+nord CE6","model":"One Pluss","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-one-pluss-1-ce2-lite","name":"1+ce2 lite","model":"One Pluss","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-one-pluss-1-ce5","name":"1+ce5","model":"One Pluss","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-one-pluss-1-ce2","name":"1+ce2","model":"One Pluss","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-one-pluss-1-ce3-lite","name":"1+ce3 lite","model":"One Pluss","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-one-pluss-1-n6x-5g-03","name":"1+N6x(5g) [03]","model":"One Pluss","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-one-pluss-1-nord-n20","name":"1+ nord n20","model":"One Pluss","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-one-pluss-1-nord-n20-5g","name":"1+nord n20 5g","model":"One Pluss","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-iq-15r-5g-02","name":"15R 5g [02]","model":"IQ","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-iq-15-5g-01","name":"15 5g [01]","model":"IQ","category":"BACK COVER","price":0.0,"stock":0},{"id":"advance-stock-unspecified-y03","name":"Y03-","model":"Unspecified","category":"ADVANCE STOCK","price":0.0,"stock":0},{"id":"advance-stock-unspecified-rm-12-7-1kd-4pg","name":"RM 12+ -7 1kd.+ 4pg","model":"Unspecified","category":"ADVANCE STOCK","price":0.0,"stock":0},{"id":"advance-stock-unspecified-nt-10-4g","name":"NT 10 4g","model":"Unspecified","category":"ADVANCE STOCK","price":0.0,"stock":0},{"id":"oled-screen-mixed-verify-s21-ultra-oled","name":"S21 ultra oled","model":"Mixed / verify","category":"OLED SCREEN","price":0.0,"stock":0},{"id":"oled-screen-mixed-verify-s21fe","name":"S21FE","model":"Mixed / verify","category":"OLED SCREEN","price":0.0,"stock":0},{"id":"oled-screen-mixed-verify-f29pro-a5p-r12p-f29p","name":"f29pro,A5p,R12p,f29p+","model":"Mixed / verify","category":"OLED SCREEN","price":0.0,"stock":0},{"id":"oled-screen-mixed-verify-g85-g96-eg50fu","name":"G85,G96,eg50fu","model":"Mixed / verify","category":"OLED SCREEN","price":0.0,"stock":0},{"id":"oled-screen-mixed-verify-1-nord-5-rm-p4-rm-15","name":"1+nord 5, RM P4, RM 15","model":"Mixed / verify","category":"OLED SCREEN","price":0.0,"stock":0},{"id":"oled-screen-mixed-verify-v50-t4-iqz10-t4r-y300p","name":"V50,T4,iqz10,t4r,y300P,+","model":"Mixed / verify","category":"OLED SCREEN","price":0.0,"stock":0},{"id":"oled-screen-mixed-verify-t3p-v40e-iqz9s-y400p","name":"T3P,v40e,iqz9s,y400P","model":"Mixed / verify","category":"OLED SCREEN","price":0.0,"stock":0},{"id":"oled-screen-mixed-verify-1-12r-rm-gt5p-1-ace3","name":"1+12r, RM GT5P,1+ace3","model":"Mixed / verify","category":"OLED SCREEN","price":0.0,"stock":0},{"id":"oled-screen-mixed-verify-x6820-0-ultra-ptx25","name":"x6820,0 Ultra,Ptx25","model":"Mixed / verify","category":"OLED SCREEN","price":0.0,"stock":0},{"id":"oled-screen-mixed-verify-rn12-rm13p-rm14-p2p","name":"RN12,RM13P,RM14, P2P","model":"Mixed / verify","category":"OLED SCREEN","price":0.0,"stock":0},{"id":"oled-screen-mixed-verify-rn9-10p-11p-12p-p1p-n60-rn8t-rn10-f27p","name":"RN9,10P+,11P,12P,P1P,N60,RN8T,RN10.,F27P","model":"Mixed / verify","category":"OLED SCREEN","price":0.0,"stock":0},{"id":"oled-screen-mixed-verify-1-n-ce3-ce4-f25p-1-10t-1-10r-rn8p","name":"1+N CE3,CE4, F25P,1+10T,1+10R,RN8p","model":"Mixed / verify","category":"OLED SCREEN","price":0.0,"stock":0},{"id":"oled-screen-mixed-verify-y1004g-y200e-v29e-v30l-t3-5g-y200-5g","name":"y1004g,y200e,v29e,v30L,t3/5g,y200/5g","model":"Mixed / verify","category":"OLED SCREEN","price":0.0,"stock":0},{"id":"oled-screen-mixed-verify-t2pro-5g-v27p-v40l-v29e-y300p-lava-agni25g","name":"T2Pro 5G,V27P,V40L,V29e,y300P, Lava agni25g","model":"Mixed / verify","category":"OLED SCREEN","price":0.0,"stock":0},{"id":"oled-screen-mixed-verify-v29-5g-v29p-x90-x90p","name":"V29 5G, V29P,x90,x90P","model":"Mixed / verify","category":"OLED SCREEN","price":0.0,"stock":0},{"id":"oled-screen-mixed-verify-f21-pro-5g-cph2341-a74-cph2219","name":"F21 Pro 5G/CPH2341 A74/CPH2219","model":"Mixed / verify","category":"OLED SCREEN","price":0.0,"stock":0},{"id":"oled-screen-mixed-verify-f19-cph2219-f19s-cph2223rlm8-4g","name":"F19/CPH2219 F19s/CPH2223RLM8 4G","model":"Mixed / verify","category":"OLED SCREEN","price":0.0,"stock":0},{"id":"curved-display-incell-mixed-verify-find-x3-1-9-pro-1-10-pro-find-x5-1200","name":"find x3 1+9 pro 1+10 pro find x5 1200","model":"Mixed / verify","category":"CURVED DISPLAY INCELL","price":0.0,"stock":0},{"id":"curved-display-incell-mixed-verify-1-8-findx2neo-reno-3pro-reno4-pro-1000","name":"1+8 findx2neo reno 3pro reno4 pro 1000","model":"Mixed / verify","category":"CURVED DISPLAY INCELL","price":0.0,"stock":0},{"id":"original-display-mixed-verify-1-ce2-f19-pro-1","name":"1+ce2 f19 pro 1","model":"Mixed / verify","category":"ORIGINAL DISPLAY","price":0.0,"stock":0},{"id":"i-phone-back-glass-apple-iphone11pro","name":"iphone11pro","model":"Apple","category":"I PHONE BACK GLASS","price":0.0,"stock":0},{"id":"i-phone-back-glass-apple-iphone-11","name":"iphone 11","model":"Apple","category":"I PHONE BACK GLASS","price":0.0,"stock":0},{"id":"i-phone-back-glass-apple-iphone-14-pro","name":"iphone 14 pro","model":"Apple","category":"I PHONE BACK GLASS","price":0.0,"stock":0},{"id":"i-phone-back-glass-apple-iphone-x","name":"iphone x","model":"Apple","category":"I PHONE BACK GLASS","price":0.0,"stock":0},{"id":"i-phone-back-glass-apple-iphone-12-pro","name":"iphone 12 pro","model":"Apple","category":"I PHONE BACK GLASS","price":0.0,"stock":0},{"id":"i-phone-back-glass-apple-iphone-13","name":"iphone 13","model":"Apple","category":"I PHONE BACK GLASS","price":0.0,"stock":0},{"id":"i-phone-back-glass-apple-iphone-13-pro","name":"iphone 13 pro","model":"Apple","category":"I PHONE BACK GLASS","price":0.0,"stock":0},{"id":"i-phone-back-glass-apple-iphone-13-pm","name":"iphone 13 pm","model":"Apple","category":"I PHONE BACK GLASS","price":0.0,"stock":0},{"id":"i-phone-back-glass-apple-xr-white","name":"XR- WHITE","model":"Apple","category":"I PHONE BACK GLASS","price":0.0,"stock":0},{"id":"i-phone-back-glass-apple-15","name":"15","model":"Apple","category":"I PHONE BACK GLASS","price":0.0,"stock":0},{"id":"i-phone-back-glass-apple-14","name":"14","model":"Apple","category":"I PHONE BACK GLASS","price":0.0,"stock":0},{"id":"i-phone-back-glass-apple-13apm-grey-color-cream-colour","name":"13APM grey color cream colour","model":"Apple","category":"I PHONE BACK GLASS","price":0.0,"stock":0},{"id":"i-phone-back-glass-apple-11","name":"11","model":"Apple","category":"I PHONE BACK GLASS","price":0.0,"stock":0},{"id":"i-phone-back-glass-apple-x-gold-color","name":"X gold color","model":"Apple","category":"I PHONE BACK GLASS","price":0.0,"stock":0},{"id":"i-phone-back-glass-apple-xs-cream","name":"xs cream","model":"Apple","category":"I PHONE BACK GLASS","price":0.0,"stock":0},{"id":"iphone-folder-apple-iphone-11-x","name":"iphone 11 x","model":"Apple","category":"IPHONE FOLDER","price":0.0,"stock":0},{"id":"iphone-folder-apple-iphone-12-12pro","name":"iphone 12 /12pro","model":"Apple","category":"IPHONE FOLDER","price":0.0,"stock":0},{"id":"iphone-folder-apple-iphone-13","name":"iphone 13","model":"Apple","category":"IPHONE FOLDER","price":0.0,"stock":0},{"id":"iphone-folder-apple-iphone-13-pm","name":"iphone 13 pm","model":"Apple","category":"IPHONE FOLDER","price":0.0,"stock":0},{"id":"iphone-folder-apple-iphone-14","name":"iphone 14","model":"Apple","category":"IPHONE FOLDER","price":0.0,"stock":0},{"id":"iphone-folder-apple-iphone-14-pro","name":"iphone 14 pro","model":"Apple","category":"IPHONE FOLDER","price":0.0,"stock":0},{"id":"iphone-folder-apple-iphone-15","name":"iphone 15","model":"Apple","category":"IPHONE FOLDER","price":0.0,"stock":0},{"id":"iphone-folder-apple-iphone-15-pro","name":"iphone 15 pro","model":"Apple","category":"IPHONE FOLDER","price":0.0,"stock":0},{"id":"iphone-folder-apple-iphone-15-pm","name":"iphone 15 pm","model":"Apple","category":"IPHONE FOLDER","price":0.0,"stock":0},{"id":"iphone-folder-apple-iphone-16","name":"iphone 16","model":"Apple","category":"IPHONE FOLDER","price":0.0,"stock":0},{"id":"frame-mi-a5-new","name":"A5 New","model":"MI","category":"FRAME","price":0.0,"stock":0},{"id":"frame-mi-15c","name":"15C","model":"MI","category":"FRAME","price":0.0,"stock":0},{"id":"frame-mi-note-10-4g","name":"Note 10 4G","model":"MI","category":"FRAME","price":0.0,"stock":0},{"id":"frame-vivo-y02","name":"Y02","model":"Vivo","category":"FRAME","price":0.0,"stock":0},{"id":"frame-vivo-y03","name":"Y03","model":"Vivo","category":"FRAME","price":0.0,"stock":0},{"id":"frame-vivo-y16","name":"Y16","model":"Vivo","category":"FRAME","price":0.0,"stock":0},{"id":"frame-oppo-a3x-5g","name":"A3X (5g)","model":"Oppo","category":"FRAME","price":0.0,"stock":0},{"id":"frame-oppo-a16","name":"A16","model":"Oppo","category":"FRAME","price":0.0,"stock":0},{"id":"frame-oppo-a3s","name":"A3S","model":"Oppo","category":"FRAME","price":0.0,"stock":0},{"id":"frame-oppo-a5","name":"A5","model":"Oppo","category":"FRAME","price":0.0,"stock":0},{"id":"frame-oppo-a78","name":"A78","model":"Oppo","category":"FRAME","price":0.0,"stock":0},{"id":"frame-oppo-a12","name":"A12","model":"Oppo","category":"FRAME","price":0.0,"stock":0},{"id":"frame-oppo-a5s","name":"A5S","model":"Oppo","category":"FRAME","price":0.0,"stock":0},{"id":"frame-realme-c53","name":"C53","model":"Realme","category":"FRAME","price":0.0,"stock":0},{"id":"frame-realme-realme-14x","name":"Realme 14X","model":"Realme","category":"FRAME","price":0.0,"stock":0},{"id":"frame-realme-c73","name":"C73","model":"Realme","category":"FRAME","price":0.0,"stock":0},{"id":"frame-realme-realme-8-5g","name":"Realme 8 5g","model":"Realme","category":"FRAME","price":0.0,"stock":0},{"id":"frame-realme-realme-12-plus","name":"Realme 12 Plus","model":"Realme","category":"FRAME","price":0.0,"stock":0},{"id":"frame-samsung-a13-5g","name":"A13 5g","model":"Samsung","category":"FRAME","price":0.0,"stock":0},{"id":"frame-samsung-a17","name":"A17","model":"Samsung","category":"FRAME","price":0.0,"stock":0},{"id":"frame-samsung-m01","name":"M01","model":"Samsung","category":"FRAME","price":0.0,"stock":0},{"id":"frame-samsung-a06","name":"A06","model":"Samsung","category":"FRAME","price":0.0,"stock":0},{"id":"frame-samsung-a03","name":"A03","model":"Samsung","category":"FRAME","price":0.0,"stock":0},{"id":"frame-samsung-a50","name":"A50","model":"Samsung","category":"FRAME","price":0.0,"stock":0},{"id":"frame-techno-infix-box-6","name":"Box 6","model":"Techno Infix","category":"FRAME","price":0.0,"stock":0},{"id":"back-panel-mi-note-7","name":"note 7","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-note-8","name":"note 8","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-note-8-pro","name":"note 8 pro","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-note-9-pro","name":"note 9 pro","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-note-10","name":"note 10","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-note-10-pro","name":"note 10 pro","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-note-11","name":"note 11","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-note-11-pro","name":"note 11 pro","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-mi-note-11-pro-plus","name":"mi note 11 pro plus","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-box-2","name":"Box 2","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-mi-10i","name":"mi 10i","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-a3","name":"a3","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-mi12-4g","name":"mi12 4g","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-mi12-5g","name":"mi12 5g","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-11i","name":"11i","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-mi13","name":"mi13","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-mi-10","name":"mi 10","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-mi-11-lite","name":"mi 11 lite","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-mi-11i","name":"mi 11i","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-y3","name":"y3","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-k20-pro","name":"k20 pro","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-mi-11x-black","name":"mi 11x black","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-box-3","name":"Box 3","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-mi-5a","name":"mi 5a","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-mi-6a","name":"mi 6a","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-mi-13c","name":"mi 13c","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-a5-new","name":"a5 New","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-box-4","name":"Box 4","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-7a","name":"7a","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-8a","name":"8a","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-9a","name":"9a","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-box-5","name":"Box 5","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-note-5-pro","name":"note 5 pro","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-mi-9","name":"mi 9","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-y1-lite","name":"y1 lite","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-box-6","name":"Box 6","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-mi6-pro","name":"mi6 pro","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-note-6-pro","name":"note 6 pro","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-note-10-5g","name":"note 10 5g","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-14c","name":"14c","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-10c","name":"10c","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-mi","name":"MI","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-note-9","name":"note 9","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-note-12","name":"note 12","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-a4","name":"a4","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-mi14","name":"mi14","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-mi-11","name":"mi 11","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-poco-x4","name":"poco x4","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-y4","name":"y4","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-mi-7","name":"mi 7","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-mi-note-8","name":"mi note 8","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-note-5","name":"note 5","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-10-power","name":"10 power","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-box-7","name":"Box 7","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-a2","name":"a2","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-mi8","name":"MI8","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-nt10","name":"NT10","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-note-13","name":"note 13","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-a5","name":"a5","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-mi15","name":"mi15","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-mi-12","name":"mi 12","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-poco-x5","name":"poco x5","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-y5","name":"y5","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-mi-8","name":"mi 8","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-mi-note-9","name":"mi note 9","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-note-6","name":"note 6","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-11-power","name":"11 power","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-box-8","name":"Box 8","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-mi9","name":"MI9","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-nt11","name":"NT11","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-note-14","name":"note 14","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-a6","name":"a6","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-mi16","name":"mi16","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-mi-13","name":"mi 13","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-poco-x6","name":"poco x6","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-y6","name":"y6","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-mi-note-10","name":"mi note 10","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-12-power","name":"12 power","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-box-9","name":"Box 9","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-mi10","name":"MI10","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-nt12","name":"NT12","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-note-15","name":"note 15","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-note-16","name":"note 16","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-a7","name":"a7","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-mi17","name":"mi17","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-mi-14","name":"mi 14","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-poco-x7","name":"poco x7","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-y7","name":"y7","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-mi-note-11","name":"mi note 11","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-13-power","name":"13 power","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-box-10","name":"Box 10","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-mi11","name":"MI11","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-nt13","name":"NT13","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-note-17","name":"note 17","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-note-18","name":"note 18","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-a8","name":"a8","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-mi18","name":"mi18","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-mi-15","name":"mi 15","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-poco-x8","name":"poco x8","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-y8","name":"y8","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-mi-note-12","name":"mi note 12","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-14-power","name":"14 power","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-box-11","name":"Box 11","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-mi12","name":"MI12","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-nt14","name":"NT14","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-note-19","name":"note 19","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-note-20","name":"note 20","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-a9","name":"a9","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-mi19","name":"mi19","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-mi-16","name":"mi 16","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-poco-x9","name":"poco x9","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-y9","name":"y9","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-mi-note-13","name":"mi note 13","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-15-power","name":"15 power","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-box-12","name":"Box 12","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-nt15","name":"NT15","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-note-21","name":"note 21","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-note-22","name":"note 22","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-a10","name":"a10","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-mi20","name":"mi20","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-mi-17","name":"mi 17","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-poco-x10","name":"poco x10","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-y10","name":"y10","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-mi-note-14","name":"mi note 14","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-16-power","name":"16 power","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-box-13","name":"Box 13","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-nt16","name":"NT16","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-note-23","name":"note 23","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-note-24","name":"note 24","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-a11","name":"a11","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-mi21","name":"mi21","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-mi-18","name":"mi 18","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-poco-x11","name":"poco x11","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-y11","name":"y11","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-mi-note-15","name":"mi note 15","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-17-power","name":"17 power","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-box-14","name":"Box 14","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-nt17","name":"NT17","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-note-25","name":"note 25","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-note-26","name":"note 26","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-a12","name":"a12","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-mi22","name":"mi22","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-mi-19","name":"mi 19","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-poco-x12","name":"poco x12","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-y12","name":"y12","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-mi-note-16","name":"mi note 16","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-18-power","name":"18 power","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-box-15","name":"Box 15","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-nt18","name":"NT18","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-note-27","name":"note 27","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-note-28","name":"note 28","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-a13","name":"a13","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-mi23","name":"mi23","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-mi-20","name":"mi 20","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-poco-x13","name":"poco x13","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-y13","name":"y13","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-mi-note-17","name":"mi note 17","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-19-power","name":"19 power","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-box-16","name":"Box 16","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-nt19","name":"NT19","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-note-29","name":"note 29","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-note-30","name":"note 30","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-a14","name":"a14","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-mi24","name":"mi24","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-mi-21","name":"mi 21","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-poco-x14","name":"poco x14","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-y14","name":"y14","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-mi-note-18","name":"mi note 18","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-20-power","name":"20 power","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-box-17","name":"Box 17","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-nt20","name":"NT20","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-note-31","name":"note 31","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-note-32","name":"note 32","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-a15","name":"a15","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-mi25","name":"mi25","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-mi-22","name":"mi 22","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-poco-x15","name":"poco x15","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-y15","name":"y15","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-mi-note-19","name":"mi note 19","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-21-power","name":"21 power","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-box-18","name":"Box 18","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-y12","name":"y12","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-y20","name":"y20","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-y21","name":"y21","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-y30","name":"y30","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-y51a","name":"y51a","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-y75-5g","name":"y75 5g","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-s1","name":"S1","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-box-2","name":"Box 2","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-y02s","name":"y02s","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-t2x","name":"t2x","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-y200e","name":"y200e","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-y03","name":"y03","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-v17-pro","name":"v17 pro","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-y29-back","name":"y29 back","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-vivo-y200i-t3x","name":"vivo y200i t3x","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-t2-pro-back","name":"t2 pro back","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-box-3","name":"Box 3","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-y16","name":"y16","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-y22","name":"y22","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-y35","name":"y35","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-y27","name":"y27","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-y29e","name":"y29e","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-box-4","name":"Box 4","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-y91","name":"y91","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-y81","name":"y81","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-y71","name":"y71","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-y55","name":"y55","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-y15s","name":"y15s","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-box-5","name":"Box 5","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-y19-5g","name":"Y19 5G","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-y51-pro","name":"Y51 Pro","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-y31-5g","name":"Y31 5g","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-v29e","name":"V29E","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-box-6","name":"Box 6","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-vivo","name":"Vivo","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-v6","name":"v6","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-s2","name":"S2","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-x101","name":"x101","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-y100-y201","name":"y100/y201","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-y294","name":"y294","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-y591","name":"y591","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-v22","name":"v22","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-y118","name":"y118","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-y163","name":"y163","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-y133","name":"y133","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-y173","name":"y173","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-y13","name":"y13","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-box-7","name":"Box 7","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-v7","name":"v7","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-s3","name":"S3","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-y04","name":"y04","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-x102","name":"x102","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-y100-y202","name":"y100/y202","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-y888","name":"y888","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-y1185","name":"y1185","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-v23","name":"v23","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-y208","name":"y208","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-y253","name":"y253","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-y213","name":"y213","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-y14","name":"y14","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-box-8","name":"Box 8","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-v8","name":"v8","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-s4","name":"S4","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-y05","name":"y05","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-x103","name":"x103","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-y100-y203","name":"y100/y203","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-y1482","name":"y1482","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-y1779","name":"y1779","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-v24","name":"v24","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-y298","name":"y298","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-y343","name":"y343","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-y293","name":"y293","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-y333","name":"y333","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-box-9","name":"Box 9","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-v9","name":"v9","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-s5","name":"S5","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-y06","name":"y06","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-x104","name":"x104","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-y100-y204","name":"y100/y204","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-y2076","name":"y2076","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-y2373","name":"y2373","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-v25","name":"v25","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-y388","name":"y388","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-y433","name":"y433","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-y373","name":"y373","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-y413","name":"y413","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-box-10","name":"Box 10","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-v10","name":"v10","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-s6","name":"S6","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-y07","name":"y07","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-x105","name":"x105","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-y100-y205","name":"y100/y205","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-y2670","name":"y2670","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-y2967","name":"y2967","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-v26","name":"v26","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-y478","name":"y478","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-y523","name":"y523","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-y453","name":"y453","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-y493","name":"y493","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-box-11","name":"Box 11","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-v11","name":"v11","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-s7","name":"S7","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-y08","name":"y08","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-x106","name":"x106","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-y100-y206","name":"y100/y206","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-y3264","name":"y3264","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-y3561","name":"y3561","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-v27","name":"v27","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-y568","name":"y568","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-y613","name":"y613","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-y533","name":"y533","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-y573","name":"y573","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-box-12","name":"Box 12","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-v12","name":"v12","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-s8","name":"S8","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-y09","name":"y09","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-x107","name":"x107","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-y100-y207","name":"y100/y207","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-y3858","name":"y3858","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-y4155","name":"y4155","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-v28","name":"v28","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-y658","name":"y658","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-y703","name":"y703","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-y653","name":"y653","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-box-13","name":"Box 13","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-v13","name":"v13","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-s9","name":"S9","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-y10","name":"y10","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-x108","name":"x108","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-y100-y208","name":"y100/y208","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-y4452","name":"y4452","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-y4749","name":"y4749","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-v29","name":"v29","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-y748","name":"y748","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-y793","name":"y793","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-y693","name":"y693","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-y733","name":"y733","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-box-14","name":"Box 14","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-v14","name":"v14","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-s10","name":"S10","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-y11","name":"y11","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-x109","name":"x109","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-y100-y209","name":"y100/y209","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-y5046","name":"y5046","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-y5343","name":"y5343","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-v30","name":"v30","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-y838","name":"y838","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-y883","name":"y883","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-y773","name":"y773","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-y813","name":"y813","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-box-15","name":"Box 15","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-v15","name":"v15","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-s11","name":"S11","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-x110","name":"x110","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-y100-y210","name":"y100/y210","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-y5640","name":"y5640","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-y5937","name":"y5937","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-v31","name":"v31","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-y928","name":"y928","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-y973","name":"y973","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-y853","name":"y853","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-y893","name":"y893","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-box-16","name":"Box 16","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-v16","name":"v16","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-s12","name":"S12","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-x111","name":"x111","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-y100-y211","name":"y100/y211","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-y6234","name":"y6234","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-y6531","name":"y6531","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-v32","name":"v32","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-y1018","name":"y1018","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-y1063","name":"y1063","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-y933","name":"y933","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-box-17","name":"Box 17","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-v17","name":"v17","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-s13","name":"S13","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-x112","name":"x112","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-y100-y212","name":"y100/y212","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-y6828","name":"y6828","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-y7125","name":"y7125","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-v33","name":"v33","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-y1108","name":"y1108","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-y1153","name":"y1153","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-y1013","name":"y1013","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-vivo-y1053","name":"y1053","model":"Vivo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-oppo-a1k","name":"a1k","model":"Oppo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-oppo-a5s","name":"a5s","model":"Oppo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-oppo-a37f","name":"a37f","model":"Oppo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-oppo-a15","name":"a15","model":"Oppo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-oppo-a53","name":"a53","model":"Oppo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-oppo-a38","name":"a38","model":"Oppo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-oppo-f23-5g","name":"f23 5g","model":"Oppo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-oppo-a3x","name":"a3x","model":"Oppo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-oppo-box-2","name":"Box 2","model":"Oppo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-oppo-a52","name":"a52","model":"Oppo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-oppo-a54","name":"a54","model":"Oppo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-oppo-a55","name":"a55","model":"Oppo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-oppo-a57","name":"a57","model":"Oppo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-oppo-a58","name":"a58","model":"Oppo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-oppo-a59-5g","name":"a59 5g","model":"Oppo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-oppo-reno-2z","name":"reno 2z","model":"Oppo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-oppo-a17k","name":"a17k","model":"Oppo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-oppo-rm11pro-b","name":"Rm11pro B","model":"Oppo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-oppo-box-3","name":"Box 3","model":"Oppo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-oppo-a15-full","name":"a15 full","model":"Oppo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-oppo-box-4","name":"Box 4","model":"Oppo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-oppo","name":"-","model":"Oppo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-oppo-box-5","name":"Box 5","model":"Oppo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-oppo-box-6","name":"Box 6","model":"Oppo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-oppo-oppo","name":"Oppo","model":"Oppo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-oppo-a32","name":"a32","model":"Oppo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-oppo-a77","name":"a77","model":"Oppo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-oppo-a9-2021","name":"a9 2021","model":"Oppo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-oppo-f24","name":"F24","model":"Oppo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-oppo-a13","name":"a13","model":"Oppo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-oppo-box-7","name":"Box 7","model":"Oppo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-oppo-a33","name":"a33","model":"Oppo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-oppo-a78","name":"a78","model":"Oppo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-oppo-a9-2022","name":"a9 2022","model":"Oppo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-oppo-f25","name":"F25","model":"Oppo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-oppo-a14","name":"a14","model":"Oppo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-oppo-box-8","name":"Box 8","model":"Oppo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-oppo-a34","name":"a34","model":"Oppo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-oppo-a79","name":"a79","model":"Oppo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-oppo-a9-2023","name":"a9 2023","model":"Oppo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-oppo-f26","name":"F26","model":"Oppo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-oppo-box-9","name":"Box 9","model":"Oppo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-oppo-a35","name":"a35","model":"Oppo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-oppo-a80","name":"a80","model":"Oppo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-oppo-a9-2024","name":"a9 2024","model":"Oppo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-oppo-f27","name":"F27","model":"Oppo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-oppo-a16","name":"a16","model":"Oppo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-oppo-box-10","name":"Box 10","model":"Oppo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-oppo-a36","name":"a36","model":"Oppo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-oppo-a81","name":"a81","model":"Oppo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-oppo-a9-2025","name":"a9 2025","model":"Oppo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-oppo-f28","name":"F28","model":"Oppo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-oppo-a17","name":"a17","model":"Oppo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-oppo-box-11","name":"Box 11","model":"Oppo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-oppo-a37","name":"a37","model":"Oppo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-oppo-a82","name":"a82","model":"Oppo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-oppo-a9-2026","name":"a9 2026","model":"Oppo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-oppo-f29","name":"F29","model":"Oppo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-oppo-a18","name":"a18","model":"Oppo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-oppo-box-12","name":"Box 12","model":"Oppo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-oppo-a83","name":"a83","model":"Oppo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-oppo-a9-2027","name":"a9 2027","model":"Oppo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-oppo-f30","name":"F30","model":"Oppo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-oppo-a19","name":"a19","model":"Oppo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-oppo-box-13","name":"Box 13","model":"Oppo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-oppo-a39","name":"a39","model":"Oppo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-oppo-a84","name":"a84","model":"Oppo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-oppo-a9-2028","name":"a9 2028","model":"Oppo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-oppo-f31","name":"F31","model":"Oppo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-oppo-a20","name":"a20","model":"Oppo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-oppo-box-14","name":"Box 14","model":"Oppo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-oppo-a40","name":"a40","model":"Oppo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-oppo-a85","name":"a85","model":"Oppo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-oppo-a9-2029","name":"a9 2029","model":"Oppo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-oppo-f32","name":"F32","model":"Oppo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-oppo-a21","name":"a21","model":"Oppo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-oppo-box-15","name":"Box 15","model":"Oppo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-oppo-a41","name":"a41","model":"Oppo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-oppo-a86","name":"a86","model":"Oppo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-oppo-a9-2030","name":"a9 2030","model":"Oppo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-oppo-f33","name":"F33","model":"Oppo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-oppo-a22","name":"a22","model":"Oppo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-oppo-box-16","name":"Box 16","model":"Oppo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-oppo-a42","name":"a42","model":"Oppo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-oppo-a87","name":"a87","model":"Oppo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-oppo-a9-2031","name":"a9 2031","model":"Oppo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-oppo-f34","name":"F34","model":"Oppo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-oppo-a23","name":"a23","model":"Oppo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-oppo-box-17","name":"Box 17","model":"Oppo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-oppo-a43","name":"a43","model":"Oppo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-oppo-a88","name":"a88","model":"Oppo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-oppo-a9-2032","name":"a9 2032","model":"Oppo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-oppo-f35","name":"F35","model":"Oppo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-oppo-a24","name":"a24","model":"Oppo","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-narzo-10","name":"Narzo 10","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-narzo-10a","name":"Narzo 10A","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-narzo-20a","name":"Narzo 20A","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-narzo-20","name":"Narzo 20","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-narzo-20-pro","name":"Narzo 20 Pro","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-narzo-30a","name":"Narzo 30A","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-box-2","name":"Box 2","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-narzo-50","name":"Narzo 50","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-narzo-30","name":"Narzo 30","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-ram-9i-5g","name":"Ram 9i 5g","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-narzo-50a","name":"Narzo 50A","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-narzo-30-pro","name":"Narzo 30 pro","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-box-3","name":"Box 3","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-realme-2-pro","name":"Realme 2 Pro","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-realme-2","name":"Realme 2","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-realme-14x","name":"Realme 14X","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-relame-3-pro","name":"Relame 3 Pro","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-realme-c73","name":"Realme C73","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-realme-11x-5g","name":"Realme 11X 5g","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-realme-6-pro","name":"Realme 6 Pro","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-box-4","name":"Box 4","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-realme-6i","name":"Realme 6i","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-realme-7","name":"Realme 7","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-realme-8-4g","name":"Realme 8 4g","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-realme-8-5g","name":"Realme 8 5g","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-realme-5","name":"Realme 5","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-realme-5-pro","name":"Realme 5 Pro","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-realme-5i","name":"Realme 5i","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-box-5","name":"Box 5","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-rl-narzo-20a","name":"Rl-narzo-20a","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-c21y","name":"c21y","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-rl-7","name":"Rl-7","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-c35","name":"c35-","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-box-6","name":"Box 6","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-realme-12-5g","name":"Realme 12 5g","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-realme-c35","name":"Realme C35","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-realme","name":"Realme","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-narzo-11","name":"Narzo 11","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-narzo-21","name":"Narzo 21","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-ram-11-narzo-61","name":"Ram 11/Narzo 61","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-c-54","name":"C 54","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-realme-3","name":"Realme 3","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-realm-4","name":"Realm 4","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-realme-c74","name":"Realme C74","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-realme-8","name":"Realme 8","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-realme-6","name":"Realme 6","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-rl-c12","name":"Rl-c12","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-rl-8","name":"Rl-8","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-rl-p2","name":"RL-p2","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-rl-6","name":"Rl-6","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-box-7","name":"Box 7","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-realme-c64","name":"Realme C64","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-realme-c32","name":"Realme C32","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-realme-68","name":"Realme 68","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-realme-c36","name":"Realme C36","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-narzo-12","name":"Narzo 12","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-narzo-22","name":"Narzo 22","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-ram-11-narzo-62","name":"Ram 11/Narzo 62","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-c-55","name":"C 55","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-realme-4","name":"Realme 4","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-realm-5","name":"Realm 5","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-realme-c75","name":"Realme C75","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-realme-9","name":"Realme 9","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-rl-c13","name":"Rl-c13","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-rl-9","name":"Rl-9","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-rl-p3","name":"RL-p3","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-box-8","name":"Box 8","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-realme-c65","name":"Realme C65","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-realme-c33","name":"Realme C33","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-realme-69","name":"Realme 69","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-realme-c37","name":"Realme C37","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-narzo-13","name":"Narzo 13","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-narzo-23","name":"Narzo 23","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-narzo-90","name":"Narzo 90","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-ram-11-narzo-63","name":"Ram 11/Narzo 63","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-c-56","name":"C 56","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-realm-6","name":"Realm 6","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-realme-c76","name":"Realme C76","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-realme-10","name":"Realme 10","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-rl-c14","name":"Rl-c14","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-rl-10","name":"Rl-10","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-rl-p4","name":"RL-p4","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-box-9","name":"Box 9","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-realme-c66","name":"Realme C66","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-realme-c34","name":"Realme C34","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-realme-70","name":"Realme 70","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-realme-c38","name":"Realme C38","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-narzo-14","name":"Narzo 14","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-narzo-24","name":"Narzo 24","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-narzo-110","name":"Narzo 110","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-narzo-130","name":"Narzo 130","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-ram-11-narzo-64","name":"Ram 11/Narzo 64","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-c-57","name":"C 57","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-realm-7","name":"Realm 7","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-realme-c77","name":"Realme C77","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-realme-11","name":"Realme 11","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-rl-c15","name":"Rl-c15","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-rl-11","name":"Rl-11","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-rl-p5","name":"RL-p5","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-box-10","name":"Box 10","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-realme-c67","name":"Realme C67","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-realme-71","name":"Realme 71","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-realme-c39","name":"Realme C39","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-narzo-15","name":"Narzo 15","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-narzo-25","name":"Narzo 25","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-narzo-170","name":"Narzo 170","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-ram-11-narzo-65","name":"Ram 11/Narzo 65","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-c-58","name":"C 58","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-realm-8","name":"Realm 8","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-realme-c78","name":"Realme C78","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-realme-12","name":"Realme 12","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-rl-c16","name":"Rl-c16","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-rl-12","name":"Rl-12","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-rl-p6","name":"RL-p6","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-box-11","name":"Box 11","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-realme-c68","name":"Realme C68","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-realme-72","name":"Realme 72","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-realme-c40","name":"Realme C40","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-narzo-16","name":"Narzo 16","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-narzo-26","name":"Narzo 26","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-narzo-190","name":"Narzo 190","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-narzo-210","name":"Narzo 210","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-ram-11-narzo-66","name":"Ram 11/Narzo 66","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-c-59","name":"C 59","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-realm-9","name":"Realm 9","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-realme-c79","name":"Realme C79","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-realme-13","name":"Realme 13","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-rl-c17","name":"Rl-c17","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-rl-13","name":"Rl-13","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-rl-p7","name":"RL-p7","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-box-12","name":"Box 12","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-realme-c69","name":"Realme C69","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-realme-73","name":"Realme 73","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-realme-c41","name":"Realme C41","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-narzo-17","name":"Narzo 17","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-narzo-27","name":"Narzo 27","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-narzo-250","name":"Narzo 250","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-ram-11-narzo-67","name":"Ram 11/Narzo 67","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-c-60","name":"C 60","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-realm-10","name":"Realm 10","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-realme-c80","name":"Realme C80","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-realme-14","name":"Realme 14","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-rl-c18","name":"Rl-c18","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-rl-14","name":"Rl-14","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-rl-p8","name":"RL-p8","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-box-13","name":"Box 13","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-realme-c70","name":"Realme C70","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-realme-74","name":"Realme 74","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-realme-c42","name":"Realme C42","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-narzo-18","name":"Narzo 18","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-narzo-28","name":"Narzo 28","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-narzo-270","name":"Narzo 270","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-narzo-290","name":"Narzo 290","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-ram-11-narzo-68","name":"Ram 11/Narzo 68","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-c-61","name":"C 61","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-realm-11","name":"Realm 11","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-realme-c81","name":"Realme C81","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-realme-15","name":"Realme 15","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-rl-c19","name":"Rl-c19","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-rl-15","name":"Rl-15","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-rl-p9","name":"RL-p9","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-box-14","name":"Box 14","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-realme-c71","name":"Realme C71","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-realme-75","name":"Realme 75","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-realme-c43","name":"Realme C43","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-narzo-19","name":"Narzo 19","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-narzo-29","name":"Narzo 29","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-narzo-330","name":"Narzo 330","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-ram-11-narzo-69","name":"Ram 11/Narzo 69","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-c-62","name":"C 62","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-realm-12","name":"Realm 12","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-realme-16","name":"Realme 16","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-rl-c20","name":"Rl-c20","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-rl-16","name":"Rl-16","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-rl-p10","name":"RL-p10","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-box-15","name":"Box 15","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-realme-c72","name":"Realme C72","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-realme-76","name":"Realme 76","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-realme-c44","name":"Realme C44","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-narzo-350","name":"Narzo 350","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-narzo-370","name":"Narzo 370","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-ram-11-narzo-70","name":"Ram 11/Narzo 70","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-c-63","name":"C 63","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-realm-13","name":"Realm 13","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-realme-c83","name":"Realme C83","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-realme-17","name":"Realme 17","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-rl-c21","name":"Rl-c21","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-rl-17","name":"Rl-17","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-rl-p11","name":"RL-p11","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-box-16","name":"Box 16","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-realme-77","name":"Realme 77","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-realme-c45","name":"Realme C45","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-narzo-31","name":"Narzo 31","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-narzo-410","name":"Narzo 410","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-ram-11-narzo-71","name":"Ram 11/Narzo 71","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-c-64","name":"C 64","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-realm-14","name":"Realm 14","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-realme-c84","name":"Realme C84","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-realme-18","name":"Realme 18","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-rl-c22","name":"Rl-c22","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-rl-18","name":"Rl-18","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-rl-p12","name":"RL-p12","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-box-17","name":"Box 17","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-realme-78","name":"Realme 78","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-realme-c46","name":"Realme C46","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-narzo-32","name":"Narzo 32","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-narzo-430","name":"Narzo 430","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-narzo-450","name":"Narzo 450","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-ram-11-narzo-72","name":"Ram 11/Narzo 72","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-c-65","name":"C 65","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-realm-15","name":"Realm 15","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-realme-c85","name":"Realme C85","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-realme-19","name":"Realme 19","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-rl-c23","name":"Rl-c23","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-rl-19","name":"Rl-19","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-rl-p13","name":"RL-p13","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-realme-79","name":"Realme 79","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-realme-realme-c47","name":"Realme C47","model":"Realme","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-a31","name":"A31","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-a03s","name":"A03S","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-a02s","name":"A02S","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-a06-5g","name":"A06 5g","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-a12","name":"A12","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-a13-4g","name":"A13 4g","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-a13-5g","name":"A13 5g","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-a16","name":"A16","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-a17","name":"A17","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-box-2","name":"Box 2","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-a10","name":"A10","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-a21s","name":"A21S","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-a06","name":"A06","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-a22-5g","name":"A22 5g","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-a14-5g","name":"A14 5g","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-a15","name":"A15","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-box-3","name":"Box 3","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-a70","name":"A70","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-a30","name":"A30","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-a50","name":"A50","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-m13","name":"M13","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-a33","name":"A33","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-a134g","name":"a134g","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-box-4","name":"Box 4","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-box-5","name":"Box 5","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-box-6","name":"Box 6","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-samsung","name":"Samsung","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-a32","name":"A32","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-a05","name":"A05","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-a13","name":"A13","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-a18","name":"A18","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-a19","name":"A19","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-m02","name":"M02","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-a28","name":"A28","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-a07","name":"A07","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-a27","name":"A27","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-a39","name":"A39","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-m14","name":"M14","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-a60","name":"A60","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-a87","name":"A87","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-box-7","name":"Box 7","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-a14","name":"A14","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-a20","name":"A20","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-a21","name":"A21","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-m03","name":"M03","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-a37","name":"A37","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-a46","name":"A46","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-a08","name":"A08","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-a51","name":"A51","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-a63","name":"A63","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-m15","name":"M15","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-a114","name":"A114","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-a141","name":"A141","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-box-8","name":"Box 8","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-a34","name":"A34","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-a22","name":"A22","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-a23","name":"A23","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-m04","name":"M04","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-a55","name":"A55","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-a64","name":"A64","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-a09","name":"A09","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-a75","name":"A75","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-m16","name":"M16","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-a168","name":"A168","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-a195","name":"A195","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-box-9","name":"Box 9","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-a35","name":"A35","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-a24","name":"A24","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-a25","name":"A25","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-m05","name":"M05","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-a73","name":"A73","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-a82","name":"A82","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-a99","name":"A99","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-a111","name":"A111","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-m17","name":"M17","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-a222","name":"A222","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-a249","name":"A249","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-box-10","name":"Box 10","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-a36","name":"A36","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-a26","name":"A26","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-m06","name":"M06","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-a91","name":"A91","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-a100","name":"A100","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-a11","name":"A11","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-a123","name":"A123","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-a135","name":"A135","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-m18","name":"M18","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-a276","name":"A276","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-a303","name":"A303","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-box-11","name":"Box 11","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-a29","name":"A29","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-m07","name":"M07","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-a109","name":"A109","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-a118","name":"A118","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-a147","name":"A147","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-a159","name":"A159","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-m19","name":"M19","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-a330","name":"A330","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-a357","name":"A357","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-box-12","name":"Box 12","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-a38","name":"A38","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-m08","name":"M08","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-a127","name":"A127","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-a136","name":"A136","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-a171","name":"A171","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-a183","name":"A183","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-m20","name":"M20","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-a384","name":"A384","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-a411","name":"A411","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-box-13","name":"Box 13","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-m09","name":"M09","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-a145","name":"A145","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-a154","name":"A154","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-a207","name":"A207","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-m21","name":"M21","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-a438","name":"A438","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-a465","name":"A465","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-box-14","name":"Box 14","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-a40","name":"A40","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-m10","name":"M10","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-a163","name":"A163","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-a172","name":"A172","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-a219","name":"A219","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-a231","name":"A231","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-m22","name":"M22","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-a492","name":"A492","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-a519","name":"A519","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-box-15","name":"Box 15","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-a41","name":"A41","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-m11","name":"M11","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-a181","name":"A181","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-a190","name":"A190","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-a243","name":"A243","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-a255","name":"A255","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-m23","name":"M23","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-a546","name":"A546","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-a573","name":"A573","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-box-16","name":"Box 16","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-a42","name":"A42","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-m12","name":"M12","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-a199","name":"A199","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-a208","name":"A208","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-a267","name":"A267","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-a279","name":"A279","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-m24","name":"M24","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-a600","name":"A600","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-a627","name":"A627","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-box-17","name":"Box 17","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-a43","name":"A43","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-a217","name":"A217","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-a226","name":"A226","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-a291","name":"A291","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-m25","name":"M25","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-a654","name":"A654","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-samsung-a681","name":"A681","model":"Samsung","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-one-plus-nord-20se","name":"NORD 20SE","model":"One Plus","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-one-plus-ce3-lite","name":"CE3 LITE","model":"One Plus","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-one-plus-ce2-lite","name":"CE2 LITE","model":"One Plus","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-one-plus-1-7","name":"1+7","model":"One Plus","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-one-plus-1-nord","name":"1+ NORD","model":"One Plus","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-one-plus-1-6","name":"1+6","model":"One Plus","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-one-plus-1-6t","name":"1+6T","model":"One Plus","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-one-plus-1-2t","name":"1+2t","model":"One Plus","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-one-plus-box-2","name":"Box 2","model":"One Plus","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-one-plus-box-3","name":"Box 3","model":"One Plus","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-one-plus-box-4","name":"Box 4","model":"One Plus","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-one-plus-box-5","name":"Box 5","model":"One Plus","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-one-plus-box-6","name":"Box 6","model":"One Plus","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-one-plus-one-plus","name":"One Plus","model":"One Plus","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-one-plus-1-8","name":"1+8","model":"One Plus","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-one-plus-box-7","name":"Box 7","model":"One Plus","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-one-plus-1-9","name":"1+9","model":"One Plus","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-one-plus-box-8","name":"Box 8","model":"One Plus","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-one-plus-1-10","name":"1+10","model":"One Plus","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-one-plus-box-9","name":"Box 9","model":"One Plus","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-one-plus-1-11","name":"1+11","model":"One Plus","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-one-plus-box-10","name":"Box 10","model":"One Plus","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-one-plus-1-12","name":"1+12","model":"One Plus","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-one-plus-box-11","name":"Box 11","model":"One Plus","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-one-plus-1-13","name":"1+13","model":"One Plus","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-one-plus-box-12","name":"Box 12","model":"One Plus","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-one-plus-1-14","name":"1+14","model":"One Plus","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-one-plus-box-13","name":"Box 13","model":"One Plus","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-one-plus-1-15","name":"1+15","model":"One Plus","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-one-plus-box-14","name":"Box 14","model":"One Plus","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-one-plus-1-16","name":"1+16","model":"One Plus","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-one-plus-box-15","name":"Box 15","model":"One Plus","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-one-plus-1-17","name":"1+17","model":"One Plus","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-one-plus-box-16","name":"Box 16","model":"One Plus","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-one-plus-1-18","name":"1+18","model":"One Plus","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-one-plus-box-17","name":"Box 17","model":"One Plus","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-apple-iphone-x","name":"iphone x","model":"Apple","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-apple-iphone-11-pro","name":"iphone 11 pro","model":"Apple","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-apple-iphone-12","name":"iphone 12","model":"Apple","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-apple-iphone-12-pro","name":"iphone 12 pro","model":"Apple","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-apple-iphone-13","name":"iphone 13","model":"Apple","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-apple-iphone-13-pro","name":"iphone 13 pro","model":"Apple","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-apple-iphone-13-pro-max","name":"iphone 13 pro max","model":"Apple","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-apple-iphone-14-pro","name":"iphone 14 pro","model":"Apple","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-apple-iphone","name":"iphone","model":"Apple","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-apple-box-2","name":"Box 2","model":"Apple","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-apple-box-3","name":"Box 3","model":"Apple","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-apple-box-4","name":"Box 4","model":"Apple","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-apple-box-5","name":"Box 5","model":"Apple","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-apple-box-6","name":"Box 6","model":"Apple","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-apple-apple","name":"Apple","model":"Apple","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-apple-iphone-14","name":"iphone 14","model":"Apple","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-apple-box-7","name":"Box 7","model":"Apple","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-apple-iphone-15","name":"iphone 15","model":"Apple","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-apple-box-8","name":"Box 8","model":"Apple","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-apple-iphone-16","name":"iphone 16","model":"Apple","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-apple-box-9","name":"Box 9","model":"Apple","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-apple-iphone-17","name":"iphone 17","model":"Apple","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-apple-box-10","name":"Box 10","model":"Apple","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-apple-iphone-18","name":"iphone 18","model":"Apple","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-apple-box-11","name":"Box 11","model":"Apple","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-apple-iphone-19","name":"iphone 19","model":"Apple","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-apple-box-12","name":"Box 12","model":"Apple","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-apple-iphone-20","name":"iphone 20","model":"Apple","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-apple-box-13","name":"Box 13","model":"Apple","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-apple-iphone-21","name":"iphone 21","model":"Apple","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-apple-box-14","name":"Box 14","model":"Apple","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-apple-iphone-22","name":"iphone 22","model":"Apple","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-apple-box-15","name":"Box 15","model":"Apple","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-apple-iphone-23","name":"iphone 23","model":"Apple","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-apple-box-16","name":"Box 16","model":"Apple","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-apple-iphone-24","name":"iphone 24","model":"Apple","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-apple-box-17","name":"Box 17","model":"Apple","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-apple-iphone-25","name":"iphone 25","model":"Apple","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-honor-honor-9n","name":"honor 9n","model":"Honor","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-honor-box-2","name":"Box 2","model":"Honor","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-honor-box-3","name":"Box 3","model":"Honor","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-honor-box-4","name":"Box 4","model":"Honor","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-honor-box-5","name":"Box 5","model":"Honor","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-honor-box-6","name":"Box 6","model":"Honor","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-honor-honor","name":"Honor","model":"Honor","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-honor-box-7","name":"Box 7","model":"Honor","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-honor-box-8","name":"Box 8","model":"Honor","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-honor-box-9","name":"Box 9","model":"Honor","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-honor-box-10","name":"Box 10","model":"Honor","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-honor-box-11","name":"Box 11","model":"Honor","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-honor-box-12","name":"Box 12","model":"Honor","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-honor-box-13","name":"Box 13","model":"Honor","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-honor-box-14","name":"Box 14","model":"Honor","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-honor-box-15","name":"Box 15","model":"Honor","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-honor-box-16","name":"Box 16","model":"Honor","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-honor-box-17","name":"Box 17","model":"Honor","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-nt21","name":"NT21","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-note-33","name":"note 33","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-a16","name":"a16","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-mi26","name":"mi26","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-mi-23","name":"mi 23","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-poco-x16","name":"poco x16","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-y16","name":"y16","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-mi-note-20","name":"mi note 20","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"back-panel-mi-22-power","name":"22 power","model":"MI","category":"BACK PANEL","price":0.0,"stock":0},{"id":"battery-mi-bm46","name":"BM46","model":"MI","category":"BATTERY","price":0.0,"stock":0},{"id":"battery-mi-bm47","name":"BM47","model":"MI","category":"BATTERY","price":0.0,"stock":0},{"id":"battery-mi-bp42","name":"BP42","model":"MI","category":"BATTERY","price":0.0,"stock":0},{"id":"battery-mi-bn4h","name":"BN4H","model":"MI","category":"BATTERY","price":0.0,"stock":0},{"id":"battery-mi-bn4j","name":"BN4J","model":"MI","category":"BATTERY","price":0.0,"stock":0},{"id":"battery-mi-bn5g","name":"BN5G","model":"MI","category":"BATTERY","price":0.0,"stock":0},{"id":"battery-mi-bn5q","name":"BN5Q","model":"MI","category":"BATTERY","price":0.0,"stock":0},{"id":"battery-mi-bn5r","name":"BN5R","model":"MI","category":"BATTERY","price":0.0,"stock":0},{"id":"battery-mi-bn59","name":"BN59","model":"MI","category":"BATTERY","price":0.0,"stock":0},{"id":"battery-mi-bn56","name":"BN56","model":"MI","category":"BATTERY","price":0.0,"stock":0},{"id":"battery-mi-bn5j","name":"BN5J","model":"MI","category":"BATTERY","price":0.0,"stock":0},{"id":"battery-mi-bn5h","name":"BN5H","model":"MI","category":"BATTERY","price":0.0,"stock":0},{"id":"battery-mi-bn4a","name":"BN4A","model":"MI","category":"BATTERY","price":0.0,"stock":0},{"id":"battery-mi-bm5r","name":"BM5R","model":"MI","category":"BATTERY","price":0.0,"stock":0},{"id":"battery-mi-bn5p","name":"BN5P","model":"MI","category":"BATTERY","price":0.0,"stock":0},{"id":"battery-vivo-bc1","name":"BC1","model":"Vivo","category":"BATTERY","price":0.0,"stock":0},{"id":"battery-vivo-bc8","name":"BC8","model":"Vivo","category":"BATTERY","price":0.0,"stock":0},{"id":"battery-oppo-blp741","name":"BLP741","model":"Oppo","category":"BATTERY","price":0.0,"stock":0},{"id":"battery-oppo-blp707","name":"BLP707","model":"Oppo","category":"BATTERY","price":0.0,"stock":0},{"id":"battery-oppo-blp855","name":"BLP855","model":"Oppo","category":"BATTERY","price":0.0,"stock":0},{"id":"battery-oppo-blp851","name":"BLP851","model":"Oppo","category":"BATTERY","price":0.0,"stock":0},{"id":"battery-oppo-blp835","name":"BLP835","model":"Oppo","category":"BATTERY","price":0.0,"stock":0},{"id":"battery-oppo-blp875","name":"BLP875","model":"Oppo","category":"BATTERY","price":0.0,"stock":0},{"id":"battery-oppo-blp929","name":"BLP929","model":"Oppo","category":"BATTERY","price":0.0,"stock":0},{"id":"battery-samsung-m30s","name":"M30S","model":"Samsung","category":"BATTERY","price":0.0,"stock":0},{"id":"battery-samsung-a22-5g","name":"A22 5G","model":"Samsung","category":"BATTERY","price":0.0,"stock":0},{"id":"folder-vivo-y33s","name":"Y33S","model":"Vivo","category":"FOLDER","price":0.0,"stock":0},{"id":"folder-oppo-realme-c35","name":"C35","model":"Oppo | Realme","category":"FOLDER","price":0.0,"stock":0},{"id":"folder-oppo-realme-rm-x","name":"RM X","model":"Oppo | Realme","category":"FOLDER","price":0.0,"stock":0},{"id":"folder-samsung-j6","name":"J6","model":"Samsung","category":"FOLDER","price":0.0,"stock":0},{"id":"folder-samsung-a51","name":"A51","model":"Samsung","category":"FOLDER","price":0.0,"stock":0},{"id":"folder-samsung-a15","name":"A15","model":"Samsung","category":"FOLDER","price":0.0,"stock":0},{"id":"back-cover-realme-c2","name":"c2","model":"Realme","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-realme-a17k","name":"a17k","model":"Realme","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-realme-a57-4g","name":"A57 4G","model":"Realme","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-redmi-mi-9c","name":"9c","model":"Redmi mi","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-redmi-mi-mi-8","name":"mi 8","model":"Redmi mi","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-redmi-mi-note-15-pro","name":"note 15 pro","model":"Redmi mi","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-redmi-mi-mi8a","name":"mi8a","model":"Redmi mi","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-vivo-vi-t5x","name":"vi t5x","model":"vivo","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-vivo-y28-5g","name":"y28 5g","model":"vivo","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-vivo-y18e","name":"Y18E","model":"vivo","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-vivo-y03","name":"y03","model":"vivo","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-vivo-t5x","name":"t5x","model":"vivo","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-samsung-a14-5g","name":"A14 5g","model":"Samsung","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-samsung-a13-4g","name":"A13 4g","model":"Samsung","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-samsung-a05","name":"A05","model":"Samsung","category":"BACK COVER","price":0.0,"stock":0},{"id":"back-cover-samsung-f17-5g","name":"F17 5g","model":"Samsung","category":"BACK COVER","price":0.0,"stock":0},{"id":"advance-stock-unspecified-a12","name":"A12","model":"Unspecified","category":"ADVANCE STOCK","price":0.0,"stock":0},{"id":"advance-stock-unspecified-x6517","name":"x6517","model":"Unspecified","category":"ADVANCE STOCK","price":0.0,"stock":0},{"id":"advance-stock-unspecified-x6720","name":"x6720","model":"Unspecified","category":"ADVANCE STOCK","price":0.0,"stock":0},{"id":"advance-stock-unspecified-x6525","name":"x6525","model":"Unspecified","category":"ADVANCE STOCK","price":0.0,"stock":0},{"id":"advance-stock-unspecified-s1","name":"S1","model":"Unspecified","category":"ADVANCE STOCK","price":0.0,"stock":0},{"id":"advance-stock-unspecified-c11-2021","name":"C11 2021","model":"Unspecified","category":"ADVANCE STOCK","price":0.0,"stock":0},{"id":"advance-stock-unspecified-9a","name":"9A","model":"Unspecified","category":"ADVANCE STOCK","price":0.0,"stock":0},{"id":"advance-stock-unspecified-f19","name":"f19","model":"Unspecified","category":"ADVANCE STOCK","price":0.0,"stock":0},{"id":"advance-stock-unspecified-x6515","name":"X6515","model":"Unspecified","category":"ADVANCE STOCK","price":0.0,"stock":0},{"id":"advance-stock-unspecified-c20","name":"C20","model":"Unspecified","category":"ADVANCE STOCK","price":0.0,"stock":0},{"id":"i-phone-back-glass-apple-iphone-12","name":"iphone 12","model":"Apple","category":"I PHONE BACK GLASS","price":0.0,"stock":0}]''';

class Product {
  const Product({
    required this.id,
    required this.name,
    required this.model,
    required this.category,
    required this.price,
    required this.stock,
  });

  final String id;
  final String name;
  final String model;
  final String category;
  final double price;
  final int stock;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'name': name,
        'model': model,
        'category': category,
        'price': price,
        'stock': stock,
      };

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: (json['id'] ?? DateTime.now().microsecondsSinceEpoch).toString(),
      name: (json['name'] ?? '').toString(),
      model: (json['model'] ?? '').toString(),
      category: (json['category'] ?? 'Accessories').toString(),
      price: (json['price'] as num?)?.toDouble() ?? 0,
      stock: (json['stock'] as num?)?.toInt() ?? 0,
    );
  }

  Product copyWith({
    String? name,
    String? model,
    String? category,
    double? price,
    int? stock,
  }) {
    return Product(
      id: id,
      name: name ?? this.name,
      model: model ?? this.model,
      category: category ?? this.category,
      price: price ?? this.price,
      stock: stock ?? this.stock,
    );
  }
}

class AKElectricalWorksApp extends StatelessWidget {
  const AKElectricalWorksApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AK ELECTRICAL WORKS',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: dark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: orange,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
        appBarTheme: const AppBarTheme(
          backgroundColor: dark,
          foregroundColor: Colors.white,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xFF242424),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
        ),
      ),
      home: const StoreHome(),
    );
  }
}

class StoreHome extends StatefulWidget {
  const StoreHome({super.key});

  @override
  State<StoreHome> createState() => _StoreHomeState();
}

class _StoreHomeState extends State<StoreHome> {
  int tab = 0;
  bool isOwner = false;
  bool isStaff = false;
  bool loading = true;
  bool cloudBusy = false;
  bool _cloudBackupReady = false;
  bool _autoBackupRunning = false;
  Timer? _cloudBackupTimer;
  String cloudStatus = 'Cloud backup not connected';
  String language = 'English';
  String selectedCategory = 'All Parts';

  final TextEditingController homeSearch = TextEditingController();
  final TextEditingController shopSearch = TextEditingController();
  final List<Product> products = <Product>[];
  final List<Map<String, dynamic>> transactions = <Map<String, dynamic>>[];
  final List<Map<String, dynamic>> warranties = <Map<String, dynamic>>[];

  static const List<MapEntry<String, IconData>> categories =
      <MapEntry<String, IconData>>[
    MapEntry('Displays', Icons.phone_android),
    MapEntry('Batteries', Icons.battery_charging_full),
    MapEntry('Charging', Icons.bolt),
    MapEntry('Back Glass', Icons.layers),
    MapEntry('Cables', Icons.cable),
    MapEntry('Accessories', Icons.headphones),
    MapEntry('Repairing', Icons.build),
    MapEntry('FRAME', Icons.phone_android),
    MapEntry('BACK COVER', Icons.layers),
    MapEntry('BACK PANEL', Icons.layers),
    MapEntry('FOLDER', Icons.phone_android),
    MapEntry('ADVANCE STOCK', Icons.inventory_2),
    MapEntry('OLED SCREEN', Icons.phone_android),
    MapEntry('I PHONE BACK GLASS', Icons.layers),
    MapEntry('IPHONE FOLDER', Icons.phone_android),
    MapEntry('CURVED DISPLAY INCELL', Icons.phone_android),
    MapEntry('ORIGINAL DISPLAY', Icons.phone_android),
    MapEntry('All Parts', Icons.grid_view),
  ];

  bool get hindi => language == 'हिंदी';

  @override
  void initState() {
    super.initState();
    _loadProducts();
    _loadBusinessRecords();
  }

  @override
  void dispose() {
    homeSearch.dispose();
    shopSearch.dispose();
    _cloudBackupTimer?.cancel();
    super.dispose();
  }

  Future<void> _loadProducts() async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final String? saved = prefs.getString(productsStorageKey);
      bool hasSavedProducts = false;
      if (saved != null && saved.isNotEmpty) {
        final dynamic decoded = jsonDecode(saved);
        if (decoded is List && decoded.isNotEmpty) {
          products
            ..clear()
            ..addAll(decoded.whereType<Map>().map((dynamic item) =>
              Product.fromJson(Map<String, dynamic>.from(item as Map))));
          hasSavedProducts = products.isNotEmpty;
        }
      }
      if (!hasSavedProducts && !(prefs.getBool(seedImportStorageKey) ?? false)) {
        final dynamic seed = jsonDecode(seedProductsJson);
        if (seed is List) {
          products
            ..clear()
            ..addAll(seed.whereType<Map>().map((dynamic item) =>
              Product.fromJson(Map<String, dynamic>.from(item as Map))));
          await prefs.setString(productsStorageKey,
              jsonEncode(products.map((Product item) => item.toJson()).toList()));
        }
        await prefs.setBool(seedImportStorageKey, true);
      }

      // Cloud catalogue is the shared source for the app and public website.
      // Local data is retained if the device is offline or Firestore is unavailable.
      try {
        final snap = await FirebaseFirestore.instance
            .collection('public_products').where('active', isEqualTo: true).get();
        if (snap.docs.isNotEmpty) {
          final cloudProducts = snap.docs.map((doc) {
            final data = doc.data();
            return Product(
              id: doc.id,
              name: (data['name'] ?? '').toString(),
              model: (data['model'] ?? '').toString(),
              category: (data['category'] ?? 'Accessories').toString(),
              // Public catalogue intentionally contains no internal price or stock.
              price: 0,
              stock: 0,
            );
          }).where((p) => p.name.trim().isNotEmpty).toList();
          products
            ..clear()
            ..addAll(cloudProducts);
          await prefs.setString(productsStorageKey,
              jsonEncode(products.map((Product item) => item.toJson()).toList()));
        }
      } catch (cloudError) {
        debugPrint('Cloud catalogue read skipped; using local cache: $cloudError');
      }
    } catch (error) {
      debugPrint('Could not load products: $error');
    }
    if (mounted) setState(() => loading = false);
  }

  Future<void> _loadPrivateProducts() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    try {
      final snap = await FirebaseFirestore.instance.collection('products').get();
      if (snap.docs.isEmpty) return;
      final cloudProducts = snap.docs.map((doc) {
        final data = doc.data();
        return Product(
          id: doc.id,
          name: (data['name'] ?? '').toString(),
          model: (data['model'] ?? '').toString(),
          category: (data['category'] ?? 'Accessories').toString(),
          price: (data['price'] as num?)?.toDouble() ?? 0,
          stock: (data['stockQty'] as num?)?.toInt() ??
              (data['stock'] as num?)?.toInt() ?? 0,
        );
      }).where((p) => p.name.trim().isNotEmpty).toList();
      products..clear()..addAll(cloudProducts);
      if (user.uid == '8efOH2gnNhYAFJgGHFLboQkOKYN2') {
        for (var start = 0; start < snap.docs.length; start += 400) {
          final batch = FirebaseFirestore.instance.batch();
          for (final doc in snap.docs.skip(start).take(400)) {
            final data = doc.data();
            batch.set(FirebaseFirestore.instance.collection('public_products').doc(doc.id), {
              'name': (data['name'] ?? '').toString(),
              'model': (data['model'] ?? '').toString(),
              'category': (data['category'] ?? 'Accessories').toString(),
              'description': (data['description'] ?? data['category'] ?? '').toString(),
              'imageUrl': (data['imageUrl'] ?? 'images/logo.png').toString(),
              'active': data['active'] == true,
              'updatedAt': FieldValue.serverTimestamp(),
            }, SetOptions(merge: true));
          }
          await batch.commit();
        }
      }
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(productsStorageKey,
          jsonEncode(products.map((Product item) => item.toJson()).toList()));
      if (mounted) setState(() => cloudStatus = 'Private Owner/Staff catalogue loaded');
    } catch (e) {
      debugPrint('Private catalogue load failed: $e');
      if (mounted) _message('Signed in, but private product list could not load: $e');
    }
  }

  Future<void> _loadBusinessRecords() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final tx = prefs.getString(transactionsStorageKey);
      final war = prefs.getString(warrantiesStorageKey);
      if (tx != null) {
        final decoded = jsonDecode(tx);
        if (decoded is List) transactions.addAll(decoded.whereType<Map>().map((e) => Map<String, dynamic>.from(e)));
      }
      if (war != null) {
        final decoded = jsonDecode(war);
        if (decoded is List) warranties.addAll(decoded.whereType<Map>().map((e) => Map<String, dynamic>.from(e)));
      }
    } catch (e) { debugPrint('Business records load error: $e'); }
    if (mounted) setState(() {});
  }

  Future<void> _saveBusinessRecords() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(transactionsStorageKey, jsonEncode(transactions));
    await prefs.setString(warrantiesStorageKey, jsonEncode(warranties));
    _scheduleAutomaticCloudBackup();
  }

  double get _totalSales => transactions.where((e) => e['type'] == 'Sale').fold(0.0, (a, e) => a + ((e['amount'] as num?)?.toDouble() ?? 0));
  double get _totalPurchases => transactions.where((e) => e['type'] == 'Purchase').fold(0.0, (a, e) => a + ((e['amount'] as num?)?.toDouble() ?? 0));
  double get _totalExpenses => transactions.where((e) => e['type'] == 'Expense').fold(0.0, (a, e) => a + ((e['amount'] as num?)?.toDouble() ?? 0));

  Future<void> _addBusinessEntry(String type) async {
    if (!isOwner && (type == 'Expense' || type == 'Purchase' || type == 'Purchase Return')) {
      _message('This entry is available to Owner only.'); return;
    }
    final party = TextEditingController();
    final amount = TextEditingController();
    final qty = TextEditingController(text: '1');
    final note = TextEditingController();
    String? productId;
    final stockTypes = <String>{'Order In', 'Order Out', 'Sale', 'Purchase', 'Sales Return', 'Purchase Return'};
    final bool needsProduct = stockTypes.contains(type);
    await showDialog<void>(context: context, builder: (ctx) => StatefulBuilder(builder: (ctx, refresh) => AlertDialog(
      title: Text('$type Entry'),
      content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
        if (needsProduct) DropdownButtonFormField<String>(value: productId, isExpanded: true, decoration: const InputDecoration(labelText: 'Product'), items: products.map((p) => DropdownMenuItem(value: p.id, child: Text('${p.name} (${p.model})'))).toList(), onChanged: (v) => refresh(() => productId = v)),
        TextField(controller: party, decoration: const InputDecoration(labelText: 'Customer / Supplier / Party')),
        if (needsProduct) TextField(controller: qty, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Quantity')),
        TextField(controller: amount, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(labelText: 'Amount (₹)')),
        TextField(controller: note, decoration: const InputDecoration(labelText: 'Note / Reference')),
      ])),
      actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')), FilledButton(onPressed: () async {
        final q = int.tryParse(qty.text.trim()) ?? 1; final a = double.tryParse(amount.text.trim()) ?? 0;
        if (needsProduct && (productId == null || q < 1)) { _message('Select product and valid quantity.'); return; }
        if (a < 0) { _message('Enter valid amount.'); return; }
        if (needsProduct) {
          final i = products.indexWhere((p) => p.id == productId);
          if (i >= 0) {
            final add = type == 'Order In' || type == 'Purchase' || type == 'Sales Return';
            final remove = type == 'Order Out' || type == 'Sale' || type == 'Purchase Return';
            final next = products[i].stock + (add ? q : (remove ? -q : 0));
            if (next < 0) { _message('Not enough stock. Available: ${products[i].stock}'); return; }
            products[i] = products[i].copyWith(stock: next); await _saveProducts();
          }
        }
        transactions.insert(0, {'id': DateTime.now().microsecondsSinceEpoch.toString(), 'type': type, 'party': party.text.trim(), 'productId': productId, 'quantity': q, 'amount': a, 'note': note.text.trim(), 'date': DateTime.now().toIso8601String()});
        await _saveBusinessRecords(); if (mounted) { setState(() {}); Navigator.pop(ctx); _message('$type saved successfully.'); }
      }, child: const Text('Save Entry'))],
    )));
    party.dispose(); amount.dispose(); qty.dispose(); note.dispose();
  }

  Future<void> _addWarranty() async {
    final customer = TextEditingController();
    final phone = TextEditingController();
    final product = TextEditingController();
    final serial = TextEditingController();
    String period = '6 Months';

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, refresh) => AlertDialog(
          title: const Text('Warranty Registration'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: customer,
                  decoration: const InputDecoration(labelText: 'Customer name'),
                ),
                TextField(
                  controller: phone,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(labelText: 'Phone number'),
                ),
                TextField(
                  controller: product,
                  decoration: const InputDecoration(labelText: 'Product / Model'),
                ),
                TextField(
                  controller: serial,
                  decoration: const InputDecoration(labelText: 'Bill / Serial number'),
                ),
                DropdownButtonFormField<String>(
                  value: period,
                  decoration: const InputDecoration(labelText: 'Warranty'),
                  items: const [
                    DropdownMenuItem(value: '3 Months', child: Text('3 Months')),
                    DropdownMenuItem(value: '6 Months', child: Text('6 Months')),
                  ],
                  onChanged: (value) => refresh(
                    () => period = value ?? '6 Months',
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () async {
                if (customer.text.trim().isEmpty ||
                    product.text.trim().isEmpty) {
                  _message('Customer and product are required.');
                  return;
                }

                warranties.insert(0, {
                  'customer': customer.text.trim(),
                  'phone': phone.text.trim(),
                  'product': product.text.trim(),
                  'serial': serial.text.trim(),
                  'period': period,
                  'date': DateTime.now().toIso8601String(),
                });
                await _saveBusinessRecords();

                if (mounted) {
                  setState(() {});
                  Navigator.pop(ctx);
                }
              },
              child: const Text('Save Warranty'),
            ),
          ],
        ),
      ),
    );
    customer.dispose(); phone.dispose(); product.dispose(); serial.dispose();
  }

  Future<void> _shareBackup() async {
    final backup = jsonEncode({'app': 'AK ELECTRICAL WORKS', 'version': 2, 'products': products.map((p) => p.toJson()).toList(), 'transactions': transactions, 'warranties': warranties, 'createdAt': DateTime.now().toIso8601String()});
    await Share.share(backup, subject: 'AK ELECTRICAL WORKS Backup JSON');
  }

  Future<void> _restoreBackup() async {
    if (!isOwner) { _message('Only Owner can restore backup.'); return; }
    final controller = TextEditingController();
    await showDialog<void>(context: context, builder: (ctx) => AlertDialog(title: const Text('Restore Backup'), content: TextField(controller: controller, maxLines: 8, decoration: const InputDecoration(hintText: 'Paste backup JSON here')), actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')), FilledButton(onPressed: () async { try { final data = jsonDecode(controller.text) as Map<String, dynamic>; final ps = (data['products'] as List).map((e) => Product.fromJson(Map<String, dynamic>.from(e))).toList(); final ts = (data['transactions'] as List? ?? []).map((e) => Map<String, dynamic>.from(e)).toList(); final ws = (data['warranties'] as List? ?? []).map((e) => Map<String, dynamic>.from(e)).toList(); products..clear()..addAll(ps); transactions..clear()..addAll(ts); warranties..clear()..addAll(ws); await _saveProducts(); await _saveBusinessRecords(); if (mounted) { setState(() {}); Navigator.pop(ctx); _message('Backup restored.'); } } catch (_) { _message('Invalid backup JSON.'); } }, child: const Text('Restore'))]));
    controller.dispose();
  }

  Future<bool> _saveProducts() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = await prefs.setString(
        productsStorageKey,
        jsonEncode(products.map((Product item) => item.toJson()).toList()),
      );
      if (!saved) {
        _message('Product save failed on this phone.');
        return false;
      }
      _scheduleAutomaticCloudBackup();

      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        debugPrint('Products saved locally. Sign in to a Firebase account to sync.');
        return true;
      }
      final ownerCloud = user.uid == '8efOH2gnNhYAFJgGHFLboQkOKYN2';
      final staffCloud = !ownerCloud && isStaff;
      if (!ownerCloud && !staffCloud) {
        debugPrint('Local save only: signed-in account is not an authorized catalog user.');
        return true;
      }

      // Write in small batches. Staff payloads deliberately omit price and stock;
      // merge:true preserves Owner-managed values already stored in Firestore.
      // Each product writes to two collections; 200 products keeps each batch <= 400 writes.
      for (var start = 0; start < products.length; start += 200) {
        final batch = FirebaseFirestore.instance.batch();
        for (final item in products.skip(start).take(200)) {
          final ref = FirebaseFirestore.instance.collection('products').doc(item.id);
          final data = <String, dynamic>{
            'name': item.name,
            'model': item.model,
            'category': item.category,
            'description': item.model.isEmpty ? item.category : item.model,
            'active': true,
            'updatedAt': FieldValue.serverTimestamp(),
          };
          if (ownerCloud) {
            data['price'] = item.price;
            data['stockQty'] = item.stock;
          }
          batch.set(ref, data, SetOptions(merge: true));
          batch.set(FirebaseFirestore.instance.collection('public_products').doc(item.id), {
            'name': item.name,
            'model': item.model,
            'category': item.category,
            'description': item.model.isEmpty ? item.category : item.model,
            'active': true,
            'updatedAt': FieldValue.serverTimestamp(),
          }, SetOptions(merge: true));
        }
        await batch.commit();
      }
      if (mounted) {
        setState(() => cloudStatus = ownerCloud
            ? 'Owner catalogue synced to website'
            : 'Staff product details synced');
      }
      return true;
    } catch (error) {
      _message('Phone save succeeded, but cloud sync failed: $error');
      debugPrint('Product cloud sync error: $error');
      return true;
    }
  }

  Future<void> _phoneOtpAccess() async {
    final phoneController = TextEditingController(text: '+91');
    final phone = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Phone OTP Login / Link'),
        content: TextField(
          controller: phoneController,
          keyboardType: TextInputType.phone,
          decoration: const InputDecoration(labelText: 'Phone number with country code', hintText: '+919876543210'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(onPressed: () {
            final value = phoneController.text.trim().replaceAll(' ', '');
            if (value.startsWith('+') && value.length >= 10) Navigator.pop(ctx, value);
          }, child: const Text('Send OTP')),
        ],
      ),
    );
    phoneController.dispose();
    if (phone == null) return;

    final completer = Completer<PhoneAuthCredential?>();
    try {
      setState(() { cloudBusy = true; cloudStatus = 'Sending phone OTP...'; });
      await FirebaseAuth.instance.verifyPhoneNumber(
        phoneNumber: phone,
        timeout: const Duration(seconds: 60),
        verificationCompleted: (credential) {
          if (!completer.isCompleted) completer.complete(credential);
        },
        verificationFailed: (error) {
          if (!completer.isCompleted) completer.completeError(error);
        },
        codeSent: (verificationId, forceResendingToken) async {
          final codeController = TextEditingController();
          final code = await showDialog<String>(
            context: context,
            builder: (ctx) => AlertDialog(
              title: const Text('Enter OTP'),
              content: TextField(controller: codeController, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: '6-digit OTP')),
              actions: [
                TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
                FilledButton(onPressed: () { if (codeController.text.trim().length == 6) Navigator.pop(ctx, codeController.text.trim()); }, child: const Text('Verify')),
              ],
            ),
          );
          codeController.dispose();
          if (!completer.isCompleted) {
            if (code == null) {
              completer.complete(null);
            } else {
              completer.complete(PhoneAuthProvider.credential(verificationId: verificationId, smsCode: code));
            }
          }
        },
        codeAutoRetrievalTimeout: (verificationId) {
          // The manual OTP dialog remains available after the SMS arrives.
        },
      );
      final credential = await completer.future;
      if (credential == null) return;
      final current = FirebaseAuth.instance.currentUser;
      if (current != null) {
        // Link OTP to the existing email account. This keeps the same Firebase UID
        // so both login methods point to exactly the same cloud backup.
        await current.linkWithCredential(credential);
      } else {
        // On a replacement phone, sign in with the phone credential already linked
        // to the Owner account. Do not create a second backup identity intentionally.
        await FirebaseAuth.instance.signInWithCredential(credential);
      }
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid == null) throw StateError('Phone login did not return an account.');
      final backup = await _cloudBackupDocument().get();
      if (current == null && !backup.exists) {
        await FirebaseAuth.instance.signOut();
        throw StateError('This phone number is not linked to an existing Owner cloud account. First sign in with the Owner email and link this phone number.');
      }
      _cloudBackupReady = backup.exists;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('ak_cloud_backup_ready_v1', _cloudBackupReady);
      if (mounted) setState(() => cloudStatus = backup.exists ? 'Phone verified • Cloud backup found' : 'Phone verified • Upload first backup');
      _message(current == null
          ? 'Phone login successful. If this number was linked to the Owner account, restore the cloud backup now.'
          : 'Phone number linked to this existing account. Email and OTP now use the same backup.');
    } on FirebaseAuthException catch (e) {
      if (mounted) setState(() => cloudStatus = 'Phone verification failed');
      _message(e.message ?? e.code);
    } catch (e) {
      if (mounted) setState(() => cloudStatus = 'Phone verification failed');
      _message('Phone OTP failed: $e');
    } finally {
      if (mounted) setState(() => cloudBusy = false);
    }
  }

  void _scheduleAutomaticCloudBackup() {
    if (!isOwner || FirebaseAuth.instance.currentUser == null || !_cloudBackupReady || cloudBusy) return;
    _cloudBackupTimer?.cancel();
    _cloudBackupTimer = Timer(const Duration(seconds: 4), () async {
      if (_autoBackupRunning || !mounted || !isOwner) return;
      _autoBackupRunning = true;
      try {
        await _uploadCloudBackup(automatic: true);
      } finally {
        _autoBackupRunning = false;
      }
    });
  }

  Future<void> _connectCloudAccount({required bool createAccount}) async {
    if (createAccount && !isOwner) {
      _message('Staff account must be created by Owner in Firebase Authentication.');
      return;
    }
    final emailController = TextEditingController();
    final passwordController = TextEditingController();
    final credentials = await showDialog<List<String>>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(createAccount ? 'Create Owner Cloud Account' : 'Firebase Account Login'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(controller: emailController, keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(labelText: 'Email')),
          const SizedBox(height: 10),
          TextField(controller: passwordController, obscureText: true,
            decoration: const InputDecoration(labelText: 'Password (minimum 6 characters)')),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(onPressed: () {
            final email = emailController.text.trim();
            final password = passwordController.text;
            if (email.isEmpty || password.length < 6) return;
            Navigator.pop(ctx, [email, password]);
          }, child: Text(createAccount ? 'Create Account' : 'Sign In')),
        ],
      ),
    );
    emailController.dispose();
    passwordController.dispose();
    if (credentials == null) return;
    try {
      setState(() { cloudBusy = true; cloudStatus = 'Connecting...'; });
      if (createAccount) {
        await FirebaseAuth.instance.createUserWithEmailAndPassword(
          email: credentials[0], password: credentials[1]);
      } else {
        await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: credentials[0], password: credentials[1]);
      }
      final signedInUser = FirebaseAuth.instance.currentUser;
      if (signedInUser != null && signedInUser.uid == '8efOH2gnNhYAFJgGHFLboQkOKYN2') {
        await FirebaseFirestore.instance.collection('users').doc(signedInUser.uid).set({
          'role': 'owner',
          'email': signedInUser.email ?? '',
          'updatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
      }
      await _loadPrivateProducts();
      final backupState = await _cloudBackupDocument().get();
      _cloudBackupReady = backupState.exists;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('ak_cloud_backup_ready_v1', _cloudBackupReady);
      if (mounted) setState(() => cloudStatus = 'Connected: ${FirebaseAuth.instance.currentUser?.email ?? ''}');
      _message(isOwner ? (backupState.exists ? 'Owner cloud account connected. Cloud backup found; restore on a new phone.' : 'Owner cloud account connected. Upload the first backup.') : 'Cloud account signed in. Staff sync is allowed only if Owner assigned the staff role in Firebase.');
    } on FirebaseAuthException catch (e) {
      if (mounted) setState(() => cloudStatus = 'Cloud login failed');
      _message(e.message ?? e.code);
    } catch (e) {
      if (mounted) setState(() => cloudStatus = 'Cloud connection failed');
      _message('Cloud connection failed: $e');
    } finally {
      if (mounted) setState(() => cloudBusy = false);
    }
  }

  Future<void> _assignStaffRole() async {
    if (!isOwner) {
      _message('Only Owner can assign Staff access.');
      return;
    }
    final owner = FirebaseAuth.instance.currentUser;
    if (owner == null || owner.uid != '8efOH2gnNhYAFJgGHFLboQkOKYN2') {
      _message('First sign in with the Owner Firebase account.');
      return;
    }
    final uidController = TextEditingController();
    final emailController = TextEditingController();
    final nameController = TextEditingController();
    final values = await showDialog<List<String>>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Assign Staff Firebase Access'),
        content: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Text('Create the Staff email/password account in Firebase Authentication first. Then enter that account UID here.'),
            TextField(controller: uidController, decoration: const InputDecoration(labelText: 'Firebase User UID *')),
            TextField(controller: emailController, keyboardType: TextInputType.emailAddress, decoration: const InputDecoration(labelText: 'Staff email')),
            TextField(controller: nameController, decoration: const InputDecoration(labelText: 'Staff name')),
          ]),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(onPressed: () {
            final uid = uidController.text.trim();
            if (uid.isEmpty) return;
            Navigator.pop(ctx, [uid, emailController.text.trim(), nameController.text.trim()]);
          }, child: const Text('Assign Staff')),
        ],
      ),
    );
    uidController.dispose();
    emailController.dispose();
    nameController.dispose();
    if (values == null) return;
    try {
      await FirebaseFirestore.instance.collection('users').doc(values[0]).set({
        'role': 'staff',
        if (values[1].isNotEmpty) 'email': values[1],
        if (values[2].isNotEmpty) 'displayName': values[2],
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
      _message('Staff access assigned. That user can now sign in to Staff Product Sync.');
    } catch (e) {
      _message('Could not assign Staff access: $e');
    }
  }

  DocumentReference<Map<String, dynamic>> _cloudBackupDocument() {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) throw StateError('Please sign in to the Owner cloud account first.');
    return FirebaseFirestore.instance
        .collection('users').doc(user.uid)
        .collection('backups').doc('ak_electrical_works');
  }

  Future<void> _replaceCloudCollection(
    String collectionName,
    List<Map<String, dynamic>> records,
    String Function(Map<String, dynamic> record, int index) documentId,
  ) async {
    final collection = _cloudBackupDocument().collection(collectionName);
    // Write the complete new copy first. Only after every write succeeds do we
    // remove stale documents, so a failed upload cannot wipe the previous copy.
    final desiredIds = <String>{};
    for (var start = 0; start < records.length; start += 400) {
      final batch = FirebaseFirestore.instance.batch();
      final slice = records.skip(start).take(400).toList();
      for (var offset = 0; offset < slice.length; offset++) {
        final index = start + offset;
        final record = Map<String, dynamic>.from(slice[offset]);
        record['backupIndex'] = index;
        final id = documentId(record, index);
        if (id.isEmpty) throw StateError('A record in $collectionName has an empty ID.');
        desiredIds.add(id);
        batch.set(collection.doc(id), record);
      }
      await batch.commit();
    }
    final oldRecords = await collection.get();
    final staleRecords = oldRecords.docs
        .where((doc) => !desiredIds.contains(doc.id))
        .toList();
    for (var start = 0; start < staleRecords.length; start += 400) {
      final batch = FirebaseFirestore.instance.batch();
      for (final doc in staleRecords.skip(start).take(400)) {
        batch.delete(doc.reference);
      }
      await batch.commit();
    }
  }

  Future<void> _uploadCloudBackup({bool automatic = false}) async {
    if (!isOwner) { _message('Only Owner can upload a cloud backup.'); return; }
    if (FirebaseAuth.instance.currentUser == null) {
      _message('First connect the Owner cloud account.');
      return;
    }
    if (products.isEmpty && automatic) return;
    if (products.isEmpty && !automatic) {
      final confirmEmpty = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Upload empty product list?'),
          content: const Text('There are no products on this phone. Continuing will clear the old cloud product list. Upload anyway?'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
            FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Continue')),
          ],
        ),
      );
      if (confirmEmpty != true) return;
    }
    try {
      setState(() { cloudBusy = true; cloudStatus = 'Uploading backup...'; });
      await _replaceCloudCollection('products', products.map((p) => p.toJson()).toList(),
          (record, index) => record['id'].toString());
      await _replaceCloudCollection('transactions', transactions,
          (record, index) => (record['id'] ?? 'transaction_$index').toString());
      await _replaceCloudCollection('warranties', warranties,
          (record, index) => 'warranty_$index');
      await _cloudBackupDocument().set({
        'app': 'AK ELECTRICAL WORKS',
        'schemaVersion': 1,
        'productCount': products.length,
        'transactionCount': transactions.length,
        'warrantyCount': warranties.length,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      _cloudBackupReady = true;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('ak_cloud_backup_ready_v1', true);
      if (mounted) setState(() => cloudStatus = 'Automatic cloud backup active');
      if (!automatic) _message('Cloud backup uploaded successfully. Automatic backup is now active.');
    } catch (e) {
      if (mounted) setState(() => cloudStatus = 'Upload failed');
      _message('Cloud upload failed: $e');
    } finally {
      if (mounted) setState(() => cloudBusy = false);
    }
  }

  Future<List<Map<String, dynamic>>> _readCloudCollection(String name) async {
    final snapshot = await _cloudBackupDocument().collection(name).get();
    final docs = snapshot.docs.toList()
      ..sort((a, b) => ((a.data()['backupIndex'] as num?)?.toInt() ?? 0)
          .compareTo((b.data()['backupIndex'] as num?)?.toInt() ?? 0));
    return docs.map((doc) {
      final data = Map<String, dynamic>.from(doc.data());
      data.remove('backupIndex');
      return data;
    }).toList();
  }

  Future<void> _downloadCloudBackup() async {
    if (!isOwner) { _message('Only Owner can restore a cloud backup.'); return; }
    if (FirebaseAuth.instance.currentUser == null) {
      _message('First connect the Owner cloud account.');
      return;
    }
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Restore Cloud Backup?'),
        content: const Text('This replaces the products, transactions and warranties on this phone with the cloud copy. Share a local backup first if needed.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Restore')),
        ],
      ),
    );
    if (confirm != true) return;
    try {
      setState(() { cloudBusy = true; cloudStatus = 'Downloading backup...'; });
      final snapshot = await _cloudBackupDocument().get();
      if (!snapshot.exists) throw StateError('No cloud backup found for this account.');
      final remoteProducts = (await _readCloudCollection('products'))
          .map((e) => Product.fromJson(e)).toList();
      final remoteTransactions = await _readCloudCollection('transactions');
      final remoteWarranties = await _readCloudCollection('warranties');
      products..clear()..addAll(remoteProducts);
      transactions..clear()..addAll(remoteTransactions);
      warranties..clear()..addAll(remoteWarranties);
      await _saveProducts();
      await _saveBusinessRecords();
      _cloudBackupReady = true;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('ak_cloud_backup_ready_v1', true);
      if (mounted) {
        setState(() => cloudStatus = 'Cloud backup restored • Automatic backup active');
        _message('Cloud backup restored to this phone.');
      }
    } catch (e) {
      if (mounted) setState(() => cloudStatus = 'Restore failed');
      _message('Cloud restore failed: $e');
    } finally {
      if (mounted) setState(() => cloudBusy = false);
    }
  }

  Future<void> _disconnectCloudAccount() async {
    if (!isOwner) { _message('Only Owner can disconnect the cloud account.'); return; }
    await FirebaseAuth.instance.signOut();
    if (mounted) setState(() => cloudStatus = 'Cloud account disconnected');
  }

  void _message(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  List<Product> get visibleProducts {
    final String query = shopSearch.text.trim().toLowerCase();
    return products.where((Product product) {
      final bool categoryMatches = selectedCategory == 'All Parts' ||
          product.category == selectedCategory;
      final bool searchMatches = query.isEmpty ||
          product.name.toLowerCase().contains(query) ||
          product.model.toLowerCase().contains(query) ||
          product.category.toLowerCase().contains(query);
      return categoryMatches && searchMatches;
    }).toList();
  }

  Future<String> _storedPin(String key, String fallback) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString(key) ?? fallback;
  }

  Future<void> _ownerLogin() async {
    final TextEditingController pinController = TextEditingController();
    final String correctPin = await _storedPin(ownerPinStorageKey, defaultOwnerPin);
    final bool? accepted = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: const Text('Owner Login'),
        content: TextField(
          controller: pinController,
          obscureText: true,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: 'Owner PIN'),
        ),
        actions: <Widget>[
          TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(dialogContext, pinController.text.trim() == correctPin), child: const Text('Login')),
        ],
      ),
    );
    pinController.dispose();
    if (!mounted) return;
    if (accepted == true) {
      setState(() { isOwner = true; isStaff = false; });
      _message('Owner mode enabled.');
    } else if (accepted == false) {
      _message('Incorrect Owner PIN.');
    }
  }

  Future<void> _staffLogin() async {
    final TextEditingController pinController = TextEditingController();
    final String correctPin = await _storedPin(staffPinStorageKey, defaultStaffPin);
    final bool? accepted = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: const Text('Staff Login'),
        content: TextField(
          controller: pinController,
          obscureText: true,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: 'Staff PIN'),
        ),
        actions: <Widget>[
          TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(dialogContext, pinController.text.trim() == correctPin), child: const Text('Login')),
        ],
      ),
    );
    pinController.dispose();
    if (!mounted) return;
    if (accepted == true) {
      setState(() { isOwner = false; isStaff = true; });
      _message('Staff mode enabled. Selling prices are read-only.');
    } else if (accepted == false) {
      _message('Incorrect Staff PIN.');
    }
  }

  Future<void> _changePin({required bool changeOwner}) async {
    if (!isOwner) { _message('Only Owner can change PINs.'); return; }
    final TextEditingController newPin = TextEditingController();
    final TextEditingController confirmPin = TextEditingController();
    final bool? saved = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: Text(changeOwner ? 'Change Owner PIN' : 'Change Staff PIN'),
        content: Column(mainAxisSize: MainAxisSize.min, children: <Widget>[
          TextField(controller: newPin, obscureText: true, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'New PIN')),
          const SizedBox(height: 10),
          TextField(controller: confirmPin, obscureText: true, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Confirm new PIN')),
        ]),
        actions: <Widget>[
          TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('Cancel')),
          FilledButton(onPressed: () {
            final String value = newPin.text.trim();
            if (value.length < 4 || value.length > 8 || !RegExp(r'^\d+$').hasMatch(value)) {
              _message('PIN must be 4 to 8 digits.'); return;
            }
            if (value != confirmPin.text.trim()) { _message('PINs do not match.'); return; }
            Navigator.pop(dialogContext, true);
          }, child: const Text('Save PIN')),
        ],
      ),
    );
    if (saved == true) {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setString(changeOwner ? ownerPinStorageKey : staffPinStorageKey, newPin.text.trim());
      if (mounted) _message(changeOwner ? 'Owner PIN changed.' : 'Staff PIN changed.');
    }
    newPin.dispose(); confirmPin.dispose();
  }

  void _openCategory(String category) {
    setState(() {
      selectedCategory = category;
      shopSearch.clear();
      tab = 1;
    });
  }

  void _searchFromHome(String value) {
    setState(() {
      shopSearch.text = value;
      selectedCategory = 'All Parts';
      tab = 1;
    });
  }

  Future<void> _showProductDialog({Product? product}) async {
    if (!isOwner && !isStaff) {
      _message('Please login as Owner or Staff to add products.');
      return;
    }
    if (product != null && !isOwner && !isStaff) {
      _message('Please login as Owner or Staff to edit product details.');
      return;
    }

    final TextEditingController nameController =
        TextEditingController(text: product?.name ?? '');
    final TextEditingController modelController =
        TextEditingController(text: product?.model ?? '');
    final TextEditingController priceController = TextEditingController(
      text: product == null ? '' : product.price.toStringAsFixed(0),
    );
    final TextEditingController stockController = TextEditingController(
      text: product == null ? '' : (product?.stock ?? 0).toString(),
    );
    String category = product?.category ?? 'Displays';
    String? errorMessage;

    await showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) => StatefulBuilder(
        builder: (BuildContext context, StateSetter refreshDialog) =>
            AlertDialog(
          title: Text(product == null ? 'Add New Product' : 'Edit Product'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                TextField(
                  controller: nameController,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Product name *',
                    hintText: 'e.g. Samsung Display',
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: modelController,
                  decoration: const InputDecoration(
                    labelText: 'Mobile model',
                    hintText: 'e.g. A14 / Y20',
                  ),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  value: category,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Category'),
                  items: categories
                      .where((MapEntry<String, IconData> item) =>
                          item.key != 'All Parts')
                      .map((MapEntry<String, IconData> item) =>
                          DropdownMenuItem<String>(
                            value: item.key,
                            child: Text(item.key),
                          ))
                      .toList(),
                  onChanged: (String? value) {
                    if (value != null) {
                      refreshDialog(() => category = value);
                    }
                  },
                ),
                const SizedBox(height: 10),
                // Owner can set price and quantity while adding OR editing.
                // Staff never receives price/quantity controls.
                if (isOwner) ...<Widget>[
                  TextField(
                    controller: priceController,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration:
                        const InputDecoration(labelText: 'Selling price (₹)'),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: stockController,
                    keyboardType: TextInputType.number,
                    decoration:
                        const InputDecoration(labelText: 'Stock quantity'),
                  ),
                ] else ...<Widget>[
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      product == null
                          ? 'Price and quantity can be added later by the Owner.'
                          : 'Staff can edit product details only. Price and stock remain unchanged.',
                      style: const TextStyle(color: Colors.orangeAccent),
                    ),
                  ),
                ],
                if (errorMessage != null) ...<Widget>[
                  const SizedBox(height: 10),
                  Text(
                    errorMessage!,
                    style: const TextStyle(color: Colors.redAccent),
                  ),
                ],
              ],
            ),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: orange,
                foregroundColor: dark,
              ),
              onPressed: () async {
                final String name = nameController.text.trim();
                // Blank price/stock fields are treated as zero.
                final double? price = !isOwner
                    ? 0
                    : (priceController.text.trim().isEmpty
                        ? 0
                        : double.tryParse(priceController.text.trim()));
                final int? stock = stockController.text.trim().isEmpty
                    ? 0
                    : int.tryParse(stockController.text.trim());

                if (name.isEmpty) {
                  refreshDialog(
                      () => errorMessage = 'Please enter product name.');
                  return;
                }
                if (isOwner && (price == null || price < 0)) {
                  refreshDialog(
                      () => errorMessage = 'Enter a valid selling price.');
                  return;
                }
                if (isOwner && (stock == null || stock < 0)) {
                  refreshDialog(
                      () => errorMessage = 'Enter a valid stock quantity.');
                  return;
                }

                if (product == null) {
                  products.add(Product(
                    id: DateTime.now().microsecondsSinceEpoch.toString(),
                    name: name,
                    model: modelController.text.trim(),
                    category: category,
                    price: isOwner ? (price ?? 0) : 0,
                    stock: isOwner ? (stock ?? 0) : 0,
                  ));
                } else {
                  final int index = products.indexWhere(
                    (Product item) => item.id == product.id,
                  );
                  if (index != -1) {
                    products[index] = product.copyWith(
                      name: name,
                      model: modelController.text.trim(),
                      category: category,
                      // Never overwrite Owner-managed values from Staff mode.
                      price: isOwner ? price : product.price,
                      stock: isOwner ? stock : product.stock,
                    );
                  }
                }

                final didSave = await _saveProducts();
                if (!mounted) return;
                if (!didSave) return;
                setState(() {});
                Navigator.pop(dialogContext);
                _message(product == null
                    ? 'Product added successfully.'
                    : 'Product updated successfully.');
              },
              child: const Text('Save Product'),
            ),
          ],
        ),
      ),
    );

    nameController.dispose();
    modelController.dispose();
    priceController.dispose();
    stockController.dispose();
  }

  Future<void> _deleteProduct(Product product) async {
    if (!isOwner) {
      _message('Only Owner can delete products.');
      return;
    }
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: const Text('Delete Product?'),
        content: Text('Delete "${product.name}" from the product list?'),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      // Require the authenticated Firebase Owner before deleting so the private
      // and public cloud catalogue cannot silently retain a deleted product.
      final user = FirebaseAuth.instance.currentUser;
      if (user == null || user.uid != '8efOH2gnNhYAFJgGHFLboQkOKYN2') {
        _message('Sign in to the Owner Firebase account before deleting cloud products.');
        return;
      }
      try {
        final batch = FirebaseFirestore.instance.batch();
        batch.delete(FirebaseFirestore.instance.collection('products').doc(product.id));
        batch.delete(FirebaseFirestore.instance.collection('public_products').doc(product.id));
        await batch.commit();
        if (!mounted) return;
        setState(() {
          products.removeWhere((Product item) => item.id == product.id);
        });
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(
          productsStorageKey,
          jsonEncode(products.map((Product item) => item.toJson()).toList()),
        );
        _message('Product deleted from phone and cloud catalogue.');
      } catch (error) {
        _message('Delete failed; product was kept on this phone. Check Firebase access and try again.');
        debugPrint('Cloud product delete failed: $error');
      }
    }
  }

  Widget _homePage() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: <Widget>[
        Text(
          hindi
              ? 'AK ELECTRICAL WORKS में आपका स्वागत है'
              : 'Welcome to AK ELECTRICAL WORKS',
          style: const TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 6),
        Text(
          hindi
              ? 'मोबाइल पार्ट्स • एक्सेसरीज • रिपेयरिंग'
              : 'Mobile Parts • Accessories • Repairing',
          style: const TextStyle(color: Colors.white70),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: homeSearch,
          textInputAction: TextInputAction.search,
          onSubmitted: _searchFromHome,
          decoration: InputDecoration(
            hintText: hindi
                ? 'पार्ट्स या मोबाइल मॉडल खोजें...'
                : 'Search parts or phone model...',
            prefixIcon: const Icon(Icons.search),
            suffixIcon: IconButton(
              icon: const Icon(Icons.arrow_forward),
              onPressed: () => _searchFromHome(homeSearch.text),
            ),
          ),
        ),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            gradient: const LinearGradient(
              colors: <Color>[Color(0xFF663600), Color(0xFF1C160F)],
            ),
            border: Border.all(color: orange),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const Text(
                'AK ELECTRICAL WORKS',
                style: TextStyle(
                  color: orange,
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                hindi
                    ? 'सभी मोबाइल पार्ट्स और एक्सेसरीज उपलब्ध'
                    : 'All Mobile Parts & Accessories Available',
                style: const TextStyle(fontSize: 15),
              ),
              const SizedBox(height: 14),
              Text(
                '${products.length} ${hindi ? 'प्रोडक्ट उपलब्ध' : 'products listed'}',
                style: const TextStyle(color: Colors.white70),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Text(
          hindi ? 'कैटेगरी चुनें' : 'Browse Categories',
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: categories.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 2.7,
          ),
          itemBuilder: (BuildContext context, int index) {
            final MapEntry<String, IconData> item = categories[index];
            return Card(
              color: const Color(0xFF202020),
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () => _openCategory(item.key),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: Row(
                    children: <Widget>[
                      Icon(item.value, color: orange),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          item.key,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _productCard(Product product) {
    return Card(
      color: const Color(0xFF202020),
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: <Widget>[
            CircleAvatar(
              backgroundColor: orange.withValues(alpha: 0.16),
              child: const Icon(Icons.phone_android, color: orange),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    product.name,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  if (product.model.isNotEmpty)
                    Text('Model: ${product.model}',
                        style: const TextStyle(color: Colors.white70)),
                  Text(
                    '${product.category} • Stock: ${product.stock}',
                    style: const TextStyle(color: Colors.white70),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '₹${product.price.toStringAsFixed(0)}',
                    style: const TextStyle(
                      color: orange,
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            if (isOwner) ...<Widget>[
              IconButton(
                tooltip: 'Edit product',
                onPressed: () => _showProductDialog(product: product),
                icon: const Icon(Icons.edit_outlined, color: orange),
              ),
              IconButton(
                tooltip: 'Delete product',
                onPressed: () => _deleteProduct(product),
                icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _shopPage() {
    final List<Product> items = visibleProducts;
    return Column(
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
          child: TextField(
            controller: shopSearch,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: hindi ? 'प्रोडक्ट खोजें...' : 'Search products...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: shopSearch.text.isEmpty
                  ? null
                  : IconButton(
                      onPressed: () {
                        shopSearch.clear();
                        setState(() {});
                      },
                      icon: const Icon(Icons.close),
                    ),
            ),
          ),
        ),
        SizedBox(
          height: 48,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            children: categories.map((MapEntry<String, IconData> item) {
              final bool selected = selectedCategory == item.key;
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: ChoiceChip(
                  label: Text(item.key),
                  selected: selected,
                  selectedColor: orange,
                  onSelected: (_) =>
                      setState(() => selectedCategory = item.key),
                ),
              );
            }).toList(),
          ),
        ),
        Expanded(
          child: items.isEmpty
              ? Center(
                  child: Text(
                    products.isEmpty
                        ? (hindi
                            ? 'अभी कोई प्रोडक्ट नहीं है। Owner Login करके जोड़ें।'
                            : 'No products yet. Owner Login to add products.')
                        : (hindi
                            ? 'कोई प्रोडक्ट नहीं मिला।'
                            : 'No matching products found.'),
                    textAlign: TextAlign.center,
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: items.length,
                  itemBuilder: (BuildContext context, int index) =>
                      _productCard(items[index]),
                ),
        ),
      ],
    );
  }

  Widget _ordersPage() {
    final actions = <(String, IconData)>[
      ('Order In', Icons.move_to_inbox), ('Order Out', Icons.outbox),
      ('Sale', Icons.point_of_sale), ('Purchase', Icons.shopping_cart),
      ('Sales Return', Icons.assignment_return), ('Purchase Return', Icons.keyboard_return),
      ('Expense', Icons.money_off),
    ];
    return ListView(padding: const EdgeInsets.all(16), children: [
      const Text('Business Management', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
      const SizedBox(height: 12),
      GridView.count(shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), crossAxisCount: 2, crossAxisSpacing: 10, mainAxisSpacing: 10, childAspectRatio: 1.7, children: [
        _summaryTile('Sales', _totalSales, Icons.trending_up), _summaryTile('Purchases', _totalPurchases, Icons.shopping_bag), _summaryTile('Expenses', _totalExpenses, Icons.receipt), _summaryTile('Net (basic)', _totalSales - _totalPurchases - _totalExpenses, Icons.account_balance_wallet),
      ]),
      const SizedBox(height: 16),
      const Text('Entries', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
      const SizedBox(height: 8),
      GridView.count(shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), crossAxisCount: 2, crossAxisSpacing: 10, mainAxisSpacing: 10, childAspectRatio: 2.4, children: actions.map((a) => FilledButton.tonalIcon(onPressed: () => _addBusinessEntry(a.$1), icon: Icon(a.$2), label: Text(a.$1))).toList()),
      const SizedBox(height: 8),
      Card(child: ListTile(leading: const Icon(Icons.verified_user, color: orange), title: const Text('Warranty Registration'), subtitle: Text('${warranties.length} records'), trailing: const Icon(Icons.chevron_right), onTap: _addWarranty)),
      Card(child: ListTile(leading: const Icon(Icons.backup, color: orange), title: const Text('Share Backup'), subtitle: const Text('Products, transactions and warranty records'), onTap: _shareBackup)),
      if (isOwner) Card(child: ListTile(leading: const Icon(Icons.restore, color: orange), title: const Text('Restore Backup'), subtitle: const Text('Paste previously shared backup JSON'), onTap: _restoreBackup)),
      const SizedBox(height: 12),
      const Text('Recent Activity', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
      if (transactions.isEmpty) const Padding(padding: EdgeInsets.all(20), child: Text('No entries yet.')),
      ...transactions.take(50).map((e) => Card(child: ListTile(leading: const Icon(Icons.receipt_long, color: orange), title: Text('${e['type']} • ₹${(e['amount'] as num? ?? 0).toStringAsFixed(2)}'), subtitle: Text('${e['party'] ?? ''}  ${e['date'] ?? ''}\n${e['note'] ?? ''}'), isThreeLine: true))),
      const SizedBox(height: 12),
      const Text('Warranty Records', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
      ...warranties.take(30).map((w) => Card(child: ListTile(leading: const Icon(Icons.verified, color: orange), title: Text('${w['customer']} • ${w['product']}'), subtitle: Text('${w['phone']} • ${w['period']} • ${w['date']}')))),
    ]);
  }

  Widget _summaryTile(String title, double value, IconData icon) => Card(color: const Color(0xFF202020), child: Padding(padding: const EdgeInsets.all(10), child: Row(children: [Icon(icon, color: orange), const SizedBox(width: 8), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [Text(title, style: const TextStyle(color: Colors.white70, fontSize: 12)), Text('₹${value.toStringAsFixed(0)}', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold))]))])));

  Widget _accountPage() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: <Widget>[
        ClipOval(child: Image.asset('assets/ak_logo.png', width: 112, height: 112, fit: BoxFit.cover)),
        const SizedBox(height: 12),
        const Center(
          child: Text(
            'AK ELECTRICAL WORKS',
            style: TextStyle(fontSize: 19, fontWeight: FontWeight.w900),
          ),
        ),
        const SizedBox(height: 20),
        Card(
          color: const Color(0xFF202020),
          child: Column(children: <Widget>[
            ListTile(
              leading: const Icon(Icons.admin_panel_settings, color: orange),
              title: const Text('Account access'),
              subtitle: Text(isOwner ? 'Owner mode active' : (isStaff ? 'Staff mode active' : 'Viewer mode')),
              trailing: TextButton(
                onPressed: (isOwner || isStaff) ? () => setState(() { isOwner = false; isStaff = false; }) : _ownerLogin,
                child: Text((isOwner || isStaff) ? 'Logout' : 'Owner Login'),
              ),
            ),
            if (!isOwner && !isStaff)
              Align(alignment: Alignment.centerRight, child: TextButton(onPressed: _staffLogin, child: const Text('Staff Login'))),
          ]),
        ),
        if (isOwner) ...<Widget>[
          Card(color: const Color(0xFF202020), child: ListTile(leading: const Icon(Icons.key, color: orange), title: const Text('Change Owner PIN'), trailing: const Icon(Icons.chevron_right), onTap: () => _changePin(changeOwner: true))),
          Card(color: const Color(0xFF202020), child: ListTile(leading: const Icon(Icons.groups, color: orange), title: const Text('Change Staff PIN'), trailing: const Icon(Icons.chevron_right), onTap: () => _changePin(changeOwner: false))),
        ],
        if (isStaff && FirebaseAuth.instance.currentUser == null) ...<Widget>[
          Card(color: const Color(0xFF202020), child: ListTile(
            leading: const Icon(Icons.cloud_sync, color: orange),
            title: const Text('Staff Product Sync Login'),
            subtitle: const Text('Sign in with the staff Firebase email and password assigned by Owner.'),
            trailing: TextButton(
              onPressed: cloudBusy ? null : () => _connectCloudAccount(createAccount: false),
              child: const Text('Sign In'),
            ),
          )),
        ],
        if (isOwner) ...<Widget>[
          Card(color: const Color(0xFF202020), child: ListTile(
            leading: const Icon(Icons.manage_accounts, color: orange),
            title: const Text('Assign Staff Firebase Access'),
            subtitle: const Text('Create staff accounts in Firebase Authentication, then assign their UID here.'),
            trailing: const Icon(Icons.chevron_right),
            onTap: _assignStaffRole,
          )),
          const SizedBox(height: 12),
          const Text('Firebase Cloud Backup', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          Card(color: const Color(0xFF202020), child: Column(children: [
            ListTile(
              leading: const Icon(Icons.cloud, color: orange),
              title: const Text('Owner Cloud Account'),
              subtitle: Text(FirebaseAuth.instance.currentUser?.email ?? cloudStatus),
              trailing: cloudBusy ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2)) : null,
            ),
            if (FirebaseAuth.instance.currentUser == null) ...[
              ListTile(leading: const Icon(Icons.login), title: const Text('Sign in to existing account'), enabled: !cloudBusy, onTap: () => _connectCloudAccount(createAccount: false)),
              ListTile(leading: const Icon(Icons.phone_android), title: const Text('Sign in with Phone OTP'), enabled: !cloudBusy, onTap: _phoneOtpAccess),
              ListTile(leading: const Icon(Icons.person_add_alt_1), title: const Text('Create Owner cloud account'), enabled: !cloudBusy, onTap: () => _connectCloudAccount(createAccount: true)),
            ] else ...[
              ListTile(leading: const Icon(Icons.phone_android), title: const Text('Link / verify phone with OTP'), enabled: !cloudBusy, onTap: _phoneOtpAccess),
              ListTile(leading: const Icon(Icons.cloud_upload), title: const Text('Upload local data to cloud'), enabled: !cloudBusy, onTap: _uploadCloudBackup),
              ListTile(leading: const Icon(Icons.cloud_download), title: const Text('Restore data from cloud'), enabled: !cloudBusy, onTap: _downloadCloudBackup),
              ListTile(leading: const Icon(Icons.logout), title: const Text('Disconnect cloud account'), enabled: !cloudBusy, onTap: _disconnectCloudAccount),
            ],
          ])),
          const Padding(padding: EdgeInsets.symmetric(horizontal: 8, vertical: 6), child: Text('First upload/restore is manual. After the first successful backup, Owner changes are backed up automatically. Link Phone OTP to the same email account before using OTP on a new phone. Local data continues offline.', style: TextStyle(color: Colors.white60, fontSize: 12))),
        ],
        Card(
          color: const Color(0xFF202020),
          child: ListTile(
            leading: const Icon(Icons.language, color: orange),
            title: const Text('Language'),
            subtitle: Text(language),
            trailing: TextButton(
              onPressed: () => setState(() {
                language = hindi ? 'English' : 'हिंदी';
              }),
              child: Text(hindi ? 'English' : 'हिंदी'),
            ),
          ),
        ),
        const Card(
          color: Color(0xFF202020),
          child: ListTile(
            leading: Icon(Icons.info_outline, color: orange),
            title: Text('App version'),
            subtitle: Text('AK Electrical Works • 1.2.2'),
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          'Note: Product prices and product changes are restricted to Owner mode in this app.',
          style: TextStyle(color: Colors.white60),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> pages = <Widget>[
      _homePage(),
      _shopPage(),
      _ordersPage(),
      _accountPage(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: <Widget>[
            ClipOval(
              child: Image.asset(
                'assets/ak_logo.png',
                width: 44,
                height: 44,
                fit: BoxFit.cover,
              ),
            ),
            SizedBox(width: 10),
            Expanded(
              child: Text(
                'AK ELECTRICAL WORKS',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900),
              ),
            ),
          ],
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => setState(
              () => language = hindi ? 'English' : 'हिंदी',
            ),
            child: Text(
              hindi ? 'EN' : 'हिंदी',
              style: const TextStyle(color: orange),
            ),
          ),
          IconButton(
            tooltip: (isOwner || isStaff) ? 'Logout' : 'Owner login',
            onPressed: (isOwner || isStaff)
                ? () => setState(() { isOwner = false; isStaff = false; })
                : _ownerLogin,
            icon: Icon(
              isOwner ? Icons.admin_panel_settings : (isStaff ? Icons.badge : Icons.lock_outline),
              color: (isOwner || isStaff) ? orange : null,
            ),
          ),
        ],
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator(color: orange))
          : IndexedStack(
              index: tab,
              children: pages,
            ),
      floatingActionButton: tab == 1 && (isOwner || isStaff)
          ? FloatingActionButton.extended(
              backgroundColor: orange,
              foregroundColor: dark,
              onPressed: () => _showProductDialog(),
              icon: const Icon(Icons.add),
              label: Text(isOwner ? 'Add Product' : 'Add Product (Price by Owner)'),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        backgroundColor: const Color(0xFF1C1C1C),
        selectedIndex: tab,
        onDestinationSelected: (int value) => setState(() => tab = value),
        destinations: const <NavigationDestination>[
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.storefront_outlined),
            label: 'Shop',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            label: 'Orders',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            label: 'Account',
          ),
        ],
      ),
    );
  }
}
