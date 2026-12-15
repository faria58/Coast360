Authentication

URL: https://upakul.coastbd.net:800/api/v1/account/login
Test accounts (passwords are NOT stored in git — ask the project lead):
- 4899, 4202 — Branch Accountant
- 7700, 6613 — Credit and Development Officer (CDO)
Password: <ask the project lead>

Method: POST
Request: {
userId:string,
password:string
}

Response:{
authToken :string,
personal: {
employeeId:int
name:string,
office:string
designation:string
Imgurl:
},
Module:[
	{
		ModuleId:int,
		ModuleName:string,
			icon:string

}
]
Menu:[
	{
		Menutext:string,
		Add:bool,
		Edit: bool,
		View:bool,
		approved:bool
}
]
}
