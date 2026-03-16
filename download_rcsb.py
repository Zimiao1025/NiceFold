import requests

url = "https://search.rcsb.org/rcsbsearch/v2/query"

query_payload = {
    "query": {
        "type": "group",
        "logical_operator": "and",
        "nodes": [
            {
                "type": "terminal",
                "service": "text",
                "parameters": {
                    "attribute": "rcsb_accession_info.initial_release_date",
                    "operator": "less_or_equal",
                    "value": "2020-05-01T00:00:00Z"
                }
            },
            {
                "type": "terminal",
                "service": "text",
                "parameters": {
                    "attribute": "rcsb_entry_info.resolution_combined",
                    "operator": "less_or_equal",
                    "value": 5
                }
            },
            # 必须包含至少 1 条蛋白链 ---
            {
                "type": "terminal",
                "service": "text",
                "parameters": {
                    "attribute": "rcsb_entry_info.polymer_entity_count_protein",
                    "operator": "greater_or_equal",
                    "value": 1
                }
            }
        ]
    },
    "request_options": {
        "return_all_hits": True
    },
    "return_type": "entry"
}

response = requests.post(url, json=query_payload)

if response.status_code == 200:
    result = response.json()
    id_list = result.get('result_set', [])
    with open("PDB_5A_20200501.txt", "w") as f:
        for pdb_id in id_list:
            f.write(f"{pdb_id}\n")
    
else:
    raise Exception(f"查询失败，错误代码: {response.status_code}")