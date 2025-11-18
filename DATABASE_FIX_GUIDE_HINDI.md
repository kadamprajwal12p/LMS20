# Database GST Fix करने का Guide

## समस्या क्या थी?

आपके database में **पुराने license purchase records** में total_cost_inr में **18% GST add** होकर save हो गया था। 

उदाहरण:
- असली amount: ₹10,000
- Database में saved: ₹11,800 (10,000 × 1.18)

## Fix क्या है?

अब **नए records** में GST add नहीं होगा (code fix हो गया है ✅)

लेकिन **पुराने records** को ठीक करने के लिए आपको SQL query run करनी होगी।

## कैसे Fix करें?

### Step 1: Database Backup लें
पहले अपना database backup जरूर बना लें!

### Step 2: SQL Query Run करें

मैंने `database_fix_remove_gst.sql` file बनाई है। इसमें 4 steps हैं:

1. **Backup** - पुराना data backup table में save होगा
2. **Preview** - देखें कि कौन से records change होंगे
3. **Update** - सभी amounts को 1.18 से divide करो (GST हटाओ)
4. **Verify** - check करो कि सही से update हुआ

### Step 3: Query कहाँ Run करें?

आप ये query यहाँ run कर सकते हैं:
- phpMyAdmin
- cPanel MySQL interface  
- या कोई भी MySQL client

## Example:

**पहले:**
- Tool: Adobe Photoshop
- Amount in DB: ₹13,534.60 (GST के साथ)

**बाद में:**
- Tool: Adobe Photoshop  
- Amount in DB: ₹11,469.15 (GST के बिना) ← सही amount!

## Important Notes:

⚠️ यह query सिर्फ **existing data** को fix करेगी

✅ **नए licenses** जो अब add होंगे उनमें automatically GST नहीं जुड़ेगा (code में fix हो चुका है)

✅ **MultiStepLicenseForm** में भी Total Amount ab bina GST ke dikhega

## Questions?

अगर कोई doubt हो तो बताएं!
