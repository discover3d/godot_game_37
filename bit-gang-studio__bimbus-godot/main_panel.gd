@tool
extends VBoxContainer

var chatID = ""
var cookieID = ""
var http_request = HTTPRequest.new()
var processing = false

func _ready():
	
	# Create an HTTP request node and connect its completion signal.
	add_child(http_request)
	http_request.request_completed.connect(self._http_request_completed)
	
	# On clicking the button, call the function _on_button_pressed
	$HBoxContainer/Button.connect("pressed", _on_button_pressed)
	
# If the user clicks the enter button	
func _input(event):
	if event is InputEventKey and event.pressed:
		if event.keycode == 4194309:
			_on_button_pressed( )

func _on_button_pressed():
	
	# If we are processing, exist
	if processing:
		return
	
	# Fetch the text from the LineEdit
	var text = $HBoxContainer/LineEdit.text

	# Clear out the LineEdit
	$HBoxContainer/LineEdit.text = ""
	
	# If text is empty, return
	if text == "":
		return

	# Indicate this is processing
	processing = true

	# Add this text to the Rich Text Label
	$RichTextLabel.append_text("[color=#AAAAAA][b]User[/b][/color]\n")
	$RichTextLabel.append_text("[color=#AAAAAA]" + text + "[/color]\n\n")
	
	# Add BimBus chat indicator
	$RichTextLabel.append_text("[color=#FFFFFF][b]BimBus[/b][/color]\n")
	
	# Show loading indicator
	$RichTextLabel.append_text("[color=#FFFFFF]...[/color]")
	
	# Create body of text to send
	var sendBody = { "message": text }
	if chatID != "":
		sendBody["id"] = chatID

	# Create the headers to be sent through
	var headers = [ "Content-Type: application/json", "Accept: application/json" ]
	
	# If the cookie is not blank, add it in
	if cookieID != "":
		headers.append("Cookie: " + cookieID)

	# Send the http request
	var body = JSON.new().stringify(sendBody)
	var error = http_request.request("http://localhost:3000/chat", headers, HTTPClient.METHOD_POST, body)
	if error != OK:
		push_error("An error occurred in the HTTP request.")

	
# Called when the HTTP request is completed.
func _http_request_completed(result, response_code, headers, body):
	
	# Fetch the response data
	var json = JSON.new()
	json.parse(body.get_string_from_utf8())
	var response = json.get_data()

	# If the cookie header is set, set the cookieID
	if cookieID == "":
		
		# Loop thorugh the headers
		for header in headers:
			
			# If this string starts with
			if header.begins_with("Set-Cookie:"):
				
				# Get the cookie
				var tCookie = header
				tCookie = header.replace("Set-Cookie: ", "")
				tCookie = (tCookie.split(";"))[0]
				cookieID = tCookie
	
	# If the ID field is empty, set it
	if chatID == "":
		chatID = response.id
		
	# Remove the final line
	$RichTextLabel.remove_paragraph($RichTextLabel.get_paragraph_count() - 1)

	# Add the message to the chat
	$RichTextLabel.append_text("[color=#FFFFFF]"+response.response+"[/color]\n\n") 

	# Indicate processing has completed
	processing = false
	


