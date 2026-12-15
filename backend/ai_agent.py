import json
def decompose_user_intent(history_logs, user_query, api_key):
    from google import genai
    from google.genai import types
    client=genai.Client(api_key=api_key)
    system="Return JSON only with vector_target (string), vector_index_choice (vibe|plot|quotes), genre_filter (string|null), max_runtime (integer|null), allow_adult (boolean). Interpret the user request and recent dialogue. For family/kids requests set allow_adult false."
    response=client.models.generate_content(model='gemini-2.5-flash',contents=f'History:\n{history_logs}\nQuery: {user_query}',config=types.GenerateContentConfig(system_instruction=system,response_mime_type='application/json',temperature=0.15))
    data=json.loads(response.text)
    if data.get('vector_index_choice') not in ('vibe','plot','quotes'): data['vector_index_choice']='vibe'
    return data
