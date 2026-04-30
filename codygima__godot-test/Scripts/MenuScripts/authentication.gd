extends Control


# Called when the node enters the scene tree for the first time.
func _ready():
	Firebase.Auth.login_succeeded.connect(login_succ)
	Firebase.Auth.signup_succeeded.connect(signup_succ)
	Firebase.Auth.login_failed.connect(login_fail)
	Firebase.Auth.signup_failed.connect(signup_fail)

#Sends login info to Firebase
func _on_log_in_pressed():
	var email = $VBoxContainer/Username.text
	var password = $VBoxContainer/Password.text
	Firebase.Auth.login_with_email_and_password(email, password)

#Sends sign up info to Firebase
func _on_sign_up_pressed():
	var email = $VBoxContainer/Username.text
	var password = $VBoxContainer/Password.text
	Firebase.Auth.signup_with_email_and_password(email, password)

#Switches to title screen upon successful login
func login_succ(auth):
	print(auth)
	$VBoxContainer2/LogInTitle.text = "Login success"
	get_tree().change_scene_to_file("res://Scenes/Menus/title_screen.tscn")

#Returns upon successful sign up
func signup_succ(auth):
	print(auth)
	$VBoxContainer2/LogInTitle.text = "Sign up success"

#Returns error upon failed login
func login_fail(error_code, message):
	print(error_code)
	print(message)
	$VBoxContainer2/LogInTitle.text = "Login failed. Error: %s" % message

#Returns error upon failed sign up
func signup_fail(error_code, message):
	print(error_code)
	print(message)
	$VBoxContainer2/LogInTitle.text = "Sign up failed. Error: %s" % message
