"""
=============================================================================
Retail Business Analytics - Dataset Generator
=============================================================================
Generates a realistic Superstore-style dataset (~10,000 rows) with:
- Core transactional fields (matching Kaggle Superstore structure)
- Extended fields: Inventory, Supplier, Shipping, Returns, Ratings
=============================================================================
"""

import pandas as pd
import numpy as np
import random
import os
from datetime import datetime, timedelta

np.random.seed(42)
random.seed(42)

# ─── MASTER LOOKUP TABLES ─────────────────────────────────────────────────────

REGIONS = {
    "West":    ["California","Washington","Oregon","Nevada","Arizona","Colorado","Utah","Montana","Idaho","Wyoming","New Mexico","Alaska","Hawaii"],
    "East":    ["New York","Pennsylvania","Ohio","Virginia","North Carolina","Georgia","Florida","Massachusetts","New Jersey","Maryland","Connecticut","Delaware","Maine","Vermont","New Hampshire","Rhode Island","West Virginia"],
    "Central": ["Texas","Illinois","Michigan","Indiana","Missouri","Wisconsin","Minnesota","Iowa","Kansas","Nebraska","South Dakota","North Dakota","Oklahoma","Arkansas","Louisiana","Mississippi","Alabama"],
    "South":   ["Tennessee","Kentucky","South Carolina","Georgia","Florida","Alabama","Mississippi","Arkansas","Louisiana","Oklahoma","Texas","Virginia","North Carolina"],
}

# Build state → region mapping (deduplicate by first assignment)
STATE_TO_REGION = {}
for region, states in REGIONS.items():
    for state in states:
        if state not in STATE_TO_REGION:
            STATE_TO_REGION[state] = region
ALL_STATES = list(STATE_TO_REGION.keys())

CITIES_BY_STATE = {
    "California":["Los Angeles","San Francisco","San Diego","Sacramento","San Jose"],
    "New York":["New York City","Buffalo","Rochester","Syracuse","Albany"],
    "Texas":["Houston","Dallas","Austin","San Antonio","Fort Worth"],
    "Florida":["Miami","Orlando","Tampa","Jacksonville","Fort Lauderdale"],
    "Illinois":["Chicago","Aurora","Rockford","Joliet","Springfield"],
    "Washington":["Seattle","Spokane","Tacoma","Bellevue","Olympia"],
    "Pennsylvania":["Philadelphia","Pittsburgh","Allentown","Erie","Reading"],
    "Ohio":["Columbus","Cleveland","Cincinnati","Toledo","Akron"],
    "Georgia":["Atlanta","Augusta","Savannah","Columbus","Macon"],
    "Michigan":["Detroit","Grand Rapids","Warren","Sterling Heights","Lansing"],
    "North Carolina":["Charlotte","Raleigh","Greensboro","Durham","Winston-Salem"],
    "Virginia":["Virginia Beach","Norfolk","Chesapeake","Richmond","Alexandria"],
    "Arizona":["Phoenix","Tucson","Mesa","Chandler","Glendale"],
    "Colorado":["Denver","Colorado Springs","Aurora","Fort Collins","Lakewood"],
    "Oregon":["Portland","Salem","Eugene","Gresham","Hillsboro"],
    "Tennessee":["Nashville","Memphis","Knoxville","Chattanooga","Clarksville"],
    "Massachusetts":["Boston","Worcester","Springfield","Lowell","Cambridge"],
    "Indiana":["Indianapolis","Fort Wayne","Evansville","South Bend","Carmel"],
    "Missouri":["Kansas City","St. Louis","Springfield","Columbia","Independence"],
    "Wisconsin":["Milwaukee","Madison","Green Bay","Kenosha","Racine"],
    "Minnesota":["Minneapolis","Saint Paul","Rochester","Duluth","Bloomington"],
    "Louisiana":["New Orleans","Baton Rouge","Shreveport","Metairie","Lafayette"],
    "Kentucky":["Louisville","Lexington","Bowling Green","Owensboro","Covington"],
    "South Carolina":["Columbia","Charleston","North Charleston","Mount Pleasant","Rock Hill"],
    "Alabama":["Birmingham","Montgomery","Huntsville","Mobile","Tuscaloosa"],
    "Nevada":["Las Vegas","Henderson","Reno","North Las Vegas","Sparks"],
    "Maryland":["Baltimore","Columbia","Germantown","Silver Spring","Waldorf"],
    "New Jersey":["Newark","Jersey City","Paterson","Elizabeth","Edison"],
    "Connecticut":["Bridgeport","New Haven","Hartford","Stamford","Waterbury"],
    "Iowa":["Des Moines","Cedar Rapids","Davenport","Sioux City","Iowa City"],
    "Kansas":["Wichita","Overland Park","Kansas City","Olathe","Topeka"],
    "Oklahoma":["Oklahoma City","Tulsa","Norman","Broken Arrow","Lawton"],
    "Mississippi":["Jackson","Gulfport","Southaven","Hattiesburg","Biloxi"],
    "Arkansas":["Little Rock","Fort Smith","Fayetteville","Springdale","Jonesboro"],
    "Nebraska":["Omaha","Lincoln","Bellevue","Grand Island","Kearney"],
    "New Mexico":["Albuquerque","Las Cruces","Rio Rancho","Santa Fe","Roswell"],
    "Idaho":["Boise","Nampa","Meridian","Idaho Falls","Pocatello"],
    "Utah":["Salt Lake City","West Valley City","Provo","West Jordan","Orem"],
    "Montana":["Billings","Missoula","Great Falls","Bozeman","Butte"],
    "Wyoming":["Cheyenne","Casper","Laramie","Gillette","Rock Springs"],
    "North Dakota":["Fargo","Bismarck","Grand Forks","Minot","West Fargo"],
    "South Dakota":["Sioux Falls","Rapid City","Aberdeen","Brookings","Watertown"],
    "Delaware":["Wilmington","Dover","Newark","Middletown","Smyrna"],
    "Maine":["Portland","Lewiston","Bangor","South Portland","Auburn"],
    "Vermont":["Burlington","Essex","South Burlington","Colchester","Rutland"],
    "New Hampshire":["Manchester","Nashua","Concord","Derry","Dover"],
    "Rhode Island":["Providence","Warwick","Cranston","Pawtucket","East Providence"],
    "West Virginia":["Charleston","Huntington","Morgantown","Parkersburg","Wheeling"],
    "Alaska":["Anchorage","Fairbanks","Juneau","Sitka","Ketchikan"],
    "Hawaii":["Honolulu","Hilo","Kailua","Kapolei","Kaneohe"],
}

# Ensure every state has a city list
for state in ALL_STATES:
    if state not in CITIES_BY_STATE:
        CITIES_BY_STATE[state] = [state + " City"]

CATEGORIES = {
    "Furniture": {
        "Bookcases":      {"base_price":(80,800),  "base_cost_ratio":(0.62,0.75), "discount_prob":0.30, "return_rate":(0.03,0.09)},
        "Chairs":         {"base_price":(50,900),  "base_cost_ratio":(0.55,0.70), "discount_prob":0.25, "return_rate":(0.02,0.07)},
        "Furnishings":    {"base_price":(10,250),  "base_cost_ratio":(0.50,0.65), "discount_prob":0.20, "return_rate":(0.01,0.05)},
        "Tables":         {"base_price":(150,2000),"base_cost_ratio":(0.68,0.82), "discount_prob":0.35, "return_rate":(0.04,0.10)},
    },
    "Office Supplies": {
        "Appliances":     {"base_price":(30,500),  "base_cost_ratio":(0.45,0.65), "discount_prob":0.20, "return_rate":(0.02,0.06)},
        "Art":            {"base_price":(5,80),    "base_cost_ratio":(0.40,0.55), "discount_prob":0.15, "return_rate":(0.01,0.03)},
        "Binders":        {"base_price":(3,300),   "base_cost_ratio":(0.38,0.55), "discount_prob":0.25, "return_rate":(0.01,0.04)},
        "Envelopes":      {"base_price":(2,50),    "base_cost_ratio":(0.35,0.50), "discount_prob":0.10, "return_rate":(0.00,0.02)},
        "Fasteners":      {"base_price":(1,30),    "base_cost_ratio":(0.30,0.45), "discount_prob":0.10, "return_rate":(0.00,0.02)},
        "Labels":         {"base_price":(2,60),    "base_cost_ratio":(0.30,0.45), "discount_prob":0.10, "return_rate":(0.00,0.02)},
        "Paper":          {"base_price":(5,150),   "base_cost_ratio":(0.38,0.55), "discount_prob":0.15, "return_rate":(0.01,0.03)},
        "Storage":        {"base_price":(10,400),  "base_cost_ratio":(0.48,0.65), "discount_prob":0.20, "return_rate":(0.01,0.05)},
        "Supplies":       {"base_price":(5,200),   "base_cost_ratio":(0.42,0.60), "discount_prob":0.18, "return_rate":(0.01,0.04)},
    },
    "Technology": {
        "Accessories":    {"base_price":(10,500),  "base_cost_ratio":(0.55,0.70), "discount_prob":0.22, "return_rate":(0.02,0.08)},
        "Copiers":        {"base_price":(200,8000),"base_cost_ratio":(0.58,0.72), "discount_prob":0.30, "return_rate":(0.03,0.08)},
        "Machines":       {"base_price":(50,2000), "base_cost_ratio":(0.60,0.75), "discount_prob":0.28, "return_rate":(0.03,0.09)},
        "Phones":         {"base_price":(20,2000), "base_cost_ratio":(0.55,0.70), "discount_prob":0.25, "return_rate":(0.02,0.07)},
    },
}

PRODUCTS = {
    "Bookcases":   ["Bush Bookcase 5-Shelf","Sauder Beginnings 3-Shelf","Altra Furniture Dakota","O'Sullivan 2-Shelf Bookcase","Mainstays 31 Bookcase"],
    "Chairs":      ["HON 5703 Pillow-Soft Series","Chromcraft Rectangular Back","Global Deluxe High-Back","Balt Lotus Chair","Iceberg OfficeWorks Swivel"],
    "Furnishings": ["Eldon Shelf Hang-It","Tensor Brushed Steel Lamp","Sauder Corner Stand","KI Furniture Intellect Table","OfficePro Aluminum Folding"],
    "Tables":      ["Bretford CR4500 Mobile Stand","Bevis 36x72 Conference Table","Lifetime 6-Foot Table","Riverside Paladin Pedestal","Lesro Somerset Series"],
    "Appliances":  ["Hoover Flair Upright","Eureka Sanitaire Commercial","Belkin Conserve Valet","Hamilton Beach Blender","Cuisinart Electric Kettle"],
    "Art":         ["Fiskars 8 Scissors","Dixon Ticonderoga Pencils","Sanford Prismacolor Markers","Avery Hi-Liter Pen-Style","Hunt Boston Ranger Sharpener"],
    "Binders":     ["Avery Heavy Duty Binder","Cardinal HOLDit Binder","Acco Pressboard Covers","Wilson Jones Ring Binder","Fellowes Laminating Pouches"],
    "Envelopes":   ["Staple Self-Sealing Envelopes","Kraft Clasp Envelopes","Quality Park Envelopes","Mead Plain #10 Envelopes","Belkin Padded Envelopes"],
    "Fasteners":   ["Acme Forged Steel Scissors","Universal 83000 Stapler","Swingline 747 Classic","Eldon S.O.S. Inbox","OIC Binder Clips Large"],
    "Labels":      ["Avery 5663 Labels","Universal 80103 Labels","Avery 5160 Address Labels","Pres-a-ply All-Purpose Labels","Maco Laser Shipping Labels"],
    "Paper":       ["Xerox 1967 Color Copier","Southworth 25% Cotton Linen","Georgia-Pacific Copy Paper","Hammermill Laser Print","Boise X-9 Multi-Use"],
    "Storage":     ["Rubbermaid CloseClose Container","Akro-Mils 39120 Stack-On","Rogers Photo Storage","Fellowes Bankers Box","Storex Large Storage Drawer"],
    "Supplies":    ["SAFCO Punched Steel Shelf","Advantus Push Pins","3M Scotch Magic Tape","Universal Binder Clips","OIC Rubber Bands Assorted"],
    "Accessories": ["Logitech M325 Wireless Mouse","Verbatim DVD+R Discs","Memorex 16x DVD-R","Belkin 7-Outlet Surgemaster","SanDisk Cruzer 32GB USB"],
    "Copiers":     ["Canon imageCLASS MF4770n","Samsung Xpress SL-M2020W","Brother HL-L2380DW","Hewlett Packard LaserJet Pro","Canon PIXMA iX6820"],
    "Machines":    ["Brother P-Touch Label Printer","GBC Shredmaster 2000S","Swingline GBC Inspire Plus","Fellowes Powershred 79Ci","Zebra GX430t Barcode Printer"],
    "Phones":      ["Apple iPhone 14 Case Bundle","Samsung Galaxy Case","Cisco IP Phone 7942G","Motorola Talkabout Radio","Panasonic KX-TGC350B Cordless"],
}

SUPPLIERS = {
    "Furniture":       ["FurniCo Wholesale","MegaFurn Distributors","OfficeLine Supply","ProDesk Vendors","ComfortSeating Inc"],
    "Office Supplies": ["OfficeMax Direct","Staples Wholesale","QuillCorp Supply","Avery Business Products","BIC Global"],
    "Technology":      ["Tech Parts Global","DigiSource Inc","CompuSupply Direct","ElectraMart B2B","GadgetWorld Wholesale"],
}

SHIP_MODES = {
    "Standard Class": {"days_range":(4,8),  "base_cost_per_unit":(2,6)},
    "Second Class":   {"days_range":(2,5),  "base_cost_per_unit":(4,9)},
    "First Class":    {"days_range":(1,3),  "base_cost_per_unit":(7,15)},
    "Same Day":       {"days_range":(0,1),  "base_cost_per_unit":(12,25)},
}

SEGMENT_WEIGHTS = {"Consumer":0.52,"Corporate":0.30,"Home Office":0.18}

# ─── GENERATION PARAMETERS ────────────────────────────────────────────────────
N_ROWS       = 10000
N_CUSTOMERS  = 793
START_DATE   = datetime(2020, 1, 1)
END_DATE     = datetime(2023, 12, 31)

# Customer pool
customer_ids   = [f"CUS-{str(i).zfill(4)}" for i in range(1, N_CUSTOMERS+1)]
customer_names = [
    f"{fn} {ln}" for fn, ln in zip(
        ["James","Mary","John","Patricia","Robert","Jennifer","Michael","Linda","William","Barbara",
         "David","Susan","Richard","Jessica","Joseph","Sarah","Thomas","Karen","Charles","Lisa",
         "Christopher","Nancy","Daniel","Betty","Matthew","Margaret","Anthony","Sandra","Mark","Ashley",
         "Donald","Dorothy","Steven","Kimberly","Paul","Emily","Andrew","Donna","Joshua","Michelle",
         "Kenneth","Carol","Kevin","Amanda","Brian","Melissa","George","Deborah","Timothy","Stephanie",
         "Ronald","Rebecca","Edward","Sharon","Jason","Laura","Jeffrey","Cynthia","Ryan","Kathleen",
         "Jacob","Amy","Gary","Angela","Nicholas","Shirley","Eric","Anna","Jonathan","Brenda",
         "Stephen","Pamela","Larry","Emma","Justin","Nicole","Scott","Helen","Brandon","Samantha",
         "Benjamin","Katherine","Samuel","Christine","Raymond","Debra","Gregory","Rachel","Frank","Carolyn",
         "Alexander","Janet","Patrick","Catherine","Jack","Maria","Dennis","Heather","Jerry","Diane"],
        ["Smith","Johnson","Williams","Brown","Jones","Garcia","Miller","Davis","Wilson","Anderson",
         "Taylor","Thomas","Moore","Jackson","Martin","Lee","Thompson","White","Harris","Sanchez",
         "Clark","Ramirez","Lewis","Robinson","Walker","Young","Allen","King","Wright","Scott",
         "Torres","Nguyen","Hill","Flores","Green","Adams","Nelson","Baker","Hall","Rivera",
         "Campbell","Mitchell","Carter","Roberts","Gomez","Phillips","Evans","Turner","Diaz","Parker",
         "Cruz","Edwards","Collins","Reyes","Stewart","Morris","Morales","Murphy","Cook","Rogers",
         "Gutierrez","Ortiz","Morgan","Cooper","Peterson","Bailey","Reed","Kelly","Howard","Ramos",
         "Kim","Cox","Ward","Richardson","Watson","Brooks","Chavez","Wood","James","Bennett",
         "Gray","Mendoza","Ruiz","Hughes","Price","Alvarez","Castillo","Sanders","Patel","Myers",
         "Long","Ross","Foster","Jimenez","Powell","Jenkins","Perry","Russell","Sullivan","Bell"]
    )
][:N_CUSTOMERS]

# Assign fixed state/city/segment per customer
cust_state   = {cid: random.choice(ALL_STATES) for cid in customer_ids}
cust_segment = {cid: random.choices(list(SEGMENT_WEIGHTS.keys()), list(SEGMENT_WEIGHTS.values()))[0] for cid in customer_ids}
cust_city    = {cid: random.choice(CITIES_BY_STATE.get(cust_state[cid], [cust_state[cid]+" City"])) for cid in customer_ids}

# Seasonal demand multiplier (peaks in Nov-Dec and Mar-Apr)
MONTHLY_DEMAND = {1:0.75, 2:0.70, 3:0.90, 4:0.95, 5:0.85, 6:0.80,
                  7:0.78, 8:0.82, 9:0.88, 10:0.92, 11:1.25, 12:1.40}

def random_date(start, end):
    return start + timedelta(days=random.randint(0,(end-start).days))

def weighted_date(start, end):
    """Bias towards high-demand months."""
    d = random_date(start, end)
    accept_prob = MONTHLY_DEMAND[d.month]
    while random.random() > accept_prob:
        d = random_date(start, end)
    return d

# ─── MAIN GENERATION LOOP ─────────────────────────────────────────────────────
rows = []
order_id_counter = 1
row_id_counter   = 1

# Decide how many rows each customer gets (power-law: most buy 5-20, top 10% buy more)
order_counts = np.random.negative_binomial(3, 0.25, N_CUSTOMERS).clip(1, 60)
total = order_counts.sum()
scale = N_ROWS / total
order_counts = (order_counts * scale).astype(int).clip(1)

for c_idx, cid in enumerate(customer_ids):
    cname  = customer_names[c_idx]
    state  = cust_state[cid]
    city   = cust_city[cid]
    region = STATE_TO_REGION.get(state, "Central")
    seg    = cust_segment[cid]

    n_orders = int(order_counts[c_idx])
    order_dates = sorted([weighted_date(START_DATE, END_DATE) for _ in range(n_orders)])

    for order_date in order_dates:
        if len(rows) >= N_ROWS:
            break
        order_id = f"CA-{order_date.year}-{str(order_id_counter).zfill(6)}"
        order_id_counter += 1

        # Items per order: 1-5
        n_items = random.choices([1,2,3,4,5], [0.40,0.30,0.16,0.09,0.05])[0]
        ship_mode = random.choices(list(SHIP_MODES.keys()), [0.60,0.20,0.15,0.05])[0]
        ship_config = SHIP_MODES[ship_mode]
        ship_delay  = random.randint(*ship_config["days_range"])
        ship_date   = order_date + timedelta(days=ship_delay)

        for _ in range(n_items):
            if len(rows) >= N_ROWS:
                break

            cat      = random.choices(list(CATEGORIES.keys()), [0.32,0.42,0.26])[0]
            sub_dict = CATEGORIES[cat]
            subcat   = random.choice(list(sub_dict.keys()))
            cfg      = sub_dict[subcat]

            product  = random.choice(PRODUCTS[subcat])
            product_id = f"PROD-{abs(hash(product)) % 900 + 100:03d}"

            unit_price  = round(random.uniform(*cfg["base_price"]), 2)
            quantity    = random.choices([1,2,3,4,5,6], [0.45,0.25,0.14,0.09,0.05,0.02])[0]
            sales       = round(unit_price * quantity, 2)

            # Discount: occasional deep discounts hurt profit (realistic Superstore behavior)
            if random.random() < cfg["discount_prob"]:
                discount = round(random.choices([0.10,0.20,0.30,0.40,0.50,0.60,0.70,0.80],
                                               [0.25,0.25,0.20,0.12,0.08,0.05,0.03,0.02])[0], 2)
            else:
                discount = 0.0
            sales_after_discount = round(sales * (1 - discount), 2)

            # Cost & profit
            cost_ratio = random.uniform(*cfg["base_cost_ratio"])
            cost       = round(sales_after_discount * cost_ratio, 2)
            ship_cost  = round(random.uniform(*ship_config["base_cost_per_unit"]) * quantity, 2)
            profit     = round(sales_after_discount - cost - ship_cost, 2)

            # Inventory fields
            inv_days      = round(random.triangular(15, 180, 60), 0)
            warehouse_stk = random.randint(0, 500)
            supplier      = random.choice(SUPPLIERS[cat])
            delivery_days = random.randint(2, 14)
            return_rate   = round(random.uniform(*cfg["return_rate"]), 3)
            cust_rating   = round(random.triangular(1.0, 5.0, 4.0), 1)
            profit_margin = round(profit / sales_after_discount * 100, 2) if sales_after_discount != 0 else 0.0
            clv_score     = round(random.uniform(100, 5000), 2)

            rows.append({
                "Row_ID":          row_id_counter,
                "Order_ID":        order_id,
                "Order_Date":      order_date.strftime("%Y-%m-%d"),
                "Ship_Date":       ship_date.strftime("%Y-%m-%d"),
                "Ship_Mode":       ship_mode,
                "Customer_ID":     cid,
                "Customer_Name":   cname,
                "Segment":         seg,
                "City":            city,
                "State":           state,
                "Region":          region,
                "Product_ID":      product_id,
                "Category":        cat,
                "Sub_Category":    subcat,
                "Product_Name":    product,
                "Quantity":        quantity,
                "Unit_Price":      unit_price,
                "Sales":           sales_after_discount,
                "Discount":        discount,
                "Cost":            cost,
                "Profit":          profit,
                "Shipping_Cost":   ship_cost,
                "Profit_Margin":   profit_margin,
                "Inventory_Days":  int(inv_days),
                "Warehouse_Stock": warehouse_stk,
                "Supplier":        supplier,
                "Delivery_Days":   delivery_days,
                "Return_Rate":     return_rate,
                "Customer_Rating": cust_rating,
            })
            row_id_counter += 1

df = pd.DataFrame(rows[:N_ROWS])
print(f"✅ Generated {len(df):,} rows")
print(f"   Customers   : {df['Customer_ID'].nunique()}")
print(f"   Orders      : {df['Order_ID'].nunique()}")
print(f"   Products    : {df['Product_Name'].nunique()}")
print(f"   Date range  : {df['Order_Date'].min()} → {df['Order_Date'].max()}")
print(f"   Total Sales : ${df['Sales'].sum():,.0f}")
print(f"   Total Profit: ${df['Profit'].sum():,.0f}")
print(f"   Avg Margin  : {df['Profit_Margin'].mean():.1f}%")
print("\nShape:", df.shape)
print(df.dtypes)

out_path = "/home/claude/Retail-Business-Analytics/Dataset/superstore_retail_data.csv"
df.to_csv(out_path, index=False)
print(f"\n✅ Saved → {out_path}")
