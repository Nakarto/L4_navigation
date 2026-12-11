# Lab L4 · answers.md (TH)

ชื่อ-สกุล: นายพัฒน์ธนิน ปลอดขาว
รหัสนักศึกษา: 67113514
ลิงก์ repo: https://github.com/Nakarto/L4_navigation

## ตาราง story → หน้าจอ → route (ข้อมูลบนลูกศร)

| Story | หน้าจอ | route / ข้อมูล |
|---|---|---|
| S1 ดูรายการ task ของฉัน | `HomeScreen` (หน้าแรก, hub) | `MaterialApp(home: HomeScreen())` |
| S2 เพิ่ม task | `AddScreen` | `push` (ไม่ส่งข้อมูลเข้า) → `pop(Task)` |
| S3 เปิด task แล้วกด done | `DetailScreen` | `push(DetailScreen(task: t))` → `pop(true)` |
| S4 กด back แล้วลิสต์ไม่หาย | ทุกหน้าจอ → Home | ปุ่ม back = `pop(null)` ลิสต์เดิมยังอยู่ |

แผนผัง: `67113514_L4_S4.png` (Home เป็น hub ทุกลูกศรเริ่มจาก Home)

## Q1 · Story สู่โค้ด
HomeScreen ตอบ S1 เพราะเป็นหน้าแรกที่แสดงลิสต์ และเป็นจุดเริ่มของลูกศรทุกเส้น ลูกศร Home → Add → Home ตอบ S2 ลูกศร Home → Detail → Home ตอบ S3 และการกด back จาก Add หรือ Detail (ได้ `null`) ตอบ S4
ตัวอย่างลูกศร S2: ขาไปคือ `home_screen.dart` บรรทัด 21 `await Navigator.push(context, MaterialPageRoute<Task>(builder: (_) => const AddScreen()))` ขากลับคือ `add_screen.dart` บรรทัด 20 `Navigator.pop(context, Task(t))` แล้ว Home เอา task ไปเพิ่มในบรรทัด 24 `setState(() => _tasks.add(task))`

## Q2 · การไหลของข้อมูล
ลิสต์ `_tasks` เป็นของ Home เพียงที่เดียว หน้าจออื่นจึงไม่ควรเข้าไปแก้ตรง ๆ Detail แค่ต้องรู้ว่าจะแสดง task ไหน จึงรับผ่าน constructor (`DetailScreen(task: t)`) ส่วน Add กับ Detail ทำแค่ส่ง "ผลลัพธ์" กลับด้วย `pop` แล้ว Home ที่ `await` อยู่เป็นคนตัดสินใจและเรียก `setState` เอง ทำให้แต่ละหน้าจอแยกกันชัด ทดสอบง่าย และข้อมูลไหลทางเดียว
ถ้าผู้ใช้กด back ค่าที่ได้คือ `null` โค้ดจึงใช้ `if (!mounted || task == null) return;` (บรรทัด 23) และ `if (!mounted || done != true) return;` (บรรทัด 31) ลิสต์ไม่เปลี่ยน ไม่ crash และไม่ใช้ `task!` เลย

## Q3 · Lifecycle
log จริง (จาก `flutter test` เคส Lifecycle ซึ่งจำลองลำดับ state ของ Android: เปิดแถว → กด Home → เปิดแอปกลับ → back):

```
Detail: initState
App: paused
Detail: dispose
```

ลำดับเป็น initState → paused → dispose เพราะ `initState` ทำงานครั้งเดียวตอน push หน้า Detail ขึ้นมา พอกดปุ่ม Home แอปไปอยู่ background จึงเกิด `onPause` ส่วนตอนเปิดแอปกลับมาหน้า Detail ยังอยู่ใน stack ไม่ถูกสร้างใหม่ (ไม่มี initState ซ้ำ) และสุดท้ายกด back หน้า Detail ถูก pop จึงเรียก `dispose` ครั้งเดียว
แอปจริงควรใช้ `onPause` บันทึกข้อมูลที่ยังไม่ได้เซฟ เช่น ลิสต์ task และสถานะ done (เช่นด้วย shared_preferences) หรือข้อความที่พิมพ์ค้างไว้ เพราะระหว่างอยู่ background ระบบอาจปิดแอปทิ้งได้โดยไม่เรียก dispose

## ตารางทดสอบ

| ประเภท | input หรือการกระทำ | ผลที่คาดหวัง | ผลจริง |
|---|---|---|---|
| Normal | + → พิมพ์ “Lab report” → Enter | แถวใหม่ “Lab report” สถานะ Open | ผ่าน: กลับ Home มีแถว “Lab report” สถานะ Open (2 แถว) |
| Boundary | + → พิมพ์แต่ช่องว่าง → Enter | อยู่หน้า Add ไม่มีอะไรเพิ่ม | ผ่าน: ยังอยู่หน้า Add กด back แล้วลิสต์ยังมี 1 แถว |
| Failure | + → กดลูกศร back โดยไม่พิมพ์ | กลับ Home ลิสต์ไม่เปลี่ยน ไม่ crash | ผ่าน: ได้ null กลับ Home ลิสต์เดิม ไม่มี exception |
| Normal | แตะแถว → Mark done | แถวนั้นแสดง Done | ผ่าน: “Read T4 notes” แสดง Done (ภาพ S1) |
| Lifecycle | เปิดแถว → ปุ่ม Home → เปิดแอปอีกครั้ง → back | initState → paused → dispose | ผ่าน: log `Detail: initState` → `App: paused` → `Detail: dispose` |

ผลรัน `flutter test`: 7 เคส (5 เคสในตาราง + เคสหน้าเริ่มต้น + เคส back จาก Detail แล้วยัง Open) → `All tests passed!`

## การใช้ AI
ใช้ Claude (Claude Code) ช่วยเขียนโค้ดตามสไลด์ Step 1–8 รันเทสต์
