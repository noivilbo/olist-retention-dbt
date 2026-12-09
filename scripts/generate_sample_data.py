"""Gera CSVs sintéticos com o MESMO esquema do dataset Olist (Kaggle).

Serve para testar o pipeline dbt sem baixar os dados reais. Os números
resultantes NÃO têm valor analítico; só os dados reais reproduzem a análise.

Uso:
    python scripts/generate_sample_data.py [pasta_saida] [n_clientes]
    OLIST_RAW_DIR=data/sample dbt build
"""
import csv
import random
import sys
from datetime import datetime, timedelta
from pathlib import Path

out = Path(sys.argv[1] if len(sys.argv) > 1 else "data/sample")
n_customers = int(sys.argv[2]) if len(sys.argv) > 2 else 6000
out.mkdir(parents=True, exist_ok=True)
rng = random.Random(42)

START, END = datetime(2016, 12, 1), datetime(2018, 9, 15)
STATUSES = ["delivered"] * 96 + ["canceled", "shipped", "unavailable", "invoiced"]
fmt = "%Y-%m-%d %H:%M:%S"

customers, orders, items, payments, reviews = [], [], [], [], []
oid = 0


def new_order(uid, purchased):
    global oid
    oid += 1
    order_id = f"o{oid:08d}"
    cust_id = f"c{oid:08d}"  # customer_id novo a cada pedido, como no Olist
    customers.append([cust_id, uid, "01000", "sao paulo", "SP"])

    status = rng.choice(STATUSES)
    estimated = (purchased + timedelta(days=rng.randint(10, 30))).replace(hour=0, minute=0, second=0)
    late = rng.random() < 0.07
    delivered = estimated + timedelta(days=rng.randint(1, 15)) if late else \
        estimated - timedelta(days=rng.randint(0, 9), hours=rng.randint(0, 20))
    delivered = delivered.replace(hour=rng.randint(8, 20), minute=rng.randint(0, 59))
    deliv_str = delivered.strftime(fmt) if status == "delivered" and rng.random() > 0.002 else ""

    orders.append([order_id, cust_id, status, purchased.strftime(fmt),
                   (purchased + timedelta(hours=1)).strftime(fmt), "", deliv_str,
                   estimated.strftime(fmt)])

    for k in range(1, rng.choice([1, 1, 1, 2, 3]) + 1):
        items.append([order_id, k, f"p{rng.randint(1, 500)}", f"s{rng.randint(1, 50)}",
                      (purchased + timedelta(days=3)).strftime(fmt),
                      round(rng.uniform(10, 300), 2), round(rng.uniform(5, 40), 2)])
    for k in range(1, rng.choice([1, 1, 1, 2]) + 1):
        payments.append([order_id, k, rng.choice(["credit_card", "boleto", "voucher"]),
                         rng.randint(1, 6), round(rng.uniform(20, 400), 2)])

    # Nota: atraso derruba a nota; ~1% dos pedidos sem avaliação
    if rng.random() > 0.01:
        probs = [0.45, 0.2, 0.15, 0.1, 0.1] if late else [0.04, 0.04, 0.09, 0.25, 0.58]
        score = rng.choices([1, 2, 3, 4, 5], probs)[0]
        created = purchased + timedelta(days=rng.randint(15, 30))
        comment = rng.choice(["", "", "Ótimo", 'Linha1\nLinha2 com "aspas", vírgula'])
        reviews.append([f"r{oid:08d}a", order_id, score, "", comment,
                        created.strftime(fmt), (created + timedelta(days=1)).strftime(fmt)])
        if rng.random() < 0.05:  # avaliação duplicada (a mais recente deve vencer)
            reviews.append([f"r{oid:08d}b", order_id, rng.randint(1, 5), "", "",
                            created.strftime(fmt), (created + timedelta(days=5)).strftime(fmt)])


span = (END - START).days
for u in range(n_customers):
    uid = f"u{u:07d}"
    first = START + timedelta(days=rng.randint(0, span), hours=rng.randint(0, 23),
                              minutes=rng.randint(0, 59))
    new_order(uid, first)
    r = rng.random()
    if r < 0.012:    # recompra no mesmo dia (pedido dividido): NÃO conta
        new_order(uid, first + timedelta(hours=rng.randint(1, 5)))
    if r > 0.975:    # recompra real
        new_order(uid, first + timedelta(days=rng.randint(1, 300)))

files = {
    "olist_customers_dataset": (["customer_id", "customer_unique_id", "customer_zip_code_prefix",
                                  "customer_city", "customer_state"], customers),
    "olist_orders_dataset": (["order_id", "customer_id", "order_status", "order_purchase_timestamp",
                               "order_approved_at", "order_delivered_carrier_date",
                               "order_delivered_customer_date", "order_estimated_delivery_date"], orders),
    "olist_order_items_dataset": (["order_id", "order_item_id", "product_id", "seller_id",
                                    "shipping_limit_date", "price", "freight_value"], items),
    "olist_order_payments_dataset": (["order_id", "payment_sequential", "payment_type",
                                       "payment_installments", "payment_value"], payments),
    "olist_order_reviews_dataset": (["review_id", "order_id", "review_score", "review_comment_title",
                                      "review_comment_message", "review_creation_date",
                                      "review_answer_timestamp"], reviews),
}
for name, (header, rows) in files.items():
    with open(out / f"{name}.csv", "w", newline="", encoding="utf-8") as f:
        w = csv.writer(f)
        w.writerow(header)
        w.writerows(rows)
    print(f"{name}.csv: {len(rows)} linhas")
