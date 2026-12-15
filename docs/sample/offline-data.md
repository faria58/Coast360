Method: GET
Url:  https://upakul.coastbd.net:802/api/v1/BulkProcess/Export
/
https://upakul.coastbd.net:802/api/v1/BulkProcess/Export?registerId=1

Request parameter: registerId 
Token:
Response: 
{
	transactionDate:date,
	components:
	[
		{
			componentId:int,
			componentName: string,
			minimumLimit: int,
			maximumLimit:int,
loanType:string
}
],
purposes:
[
	{
		purposeId:int,
		purposeName:string
}
]
	groups:[
		{
		groupId:int,		
		groupName:string,
		longitude:string,
		Latitude: string
		community:
{
	chairman:string
	vice-chairman:string
} 
}
],
	members:[
		{
		memberId:int,
groupId:int		
		memberCode:string,
memberName:string,
		contactNoOwn:string,
		presentAddress:string
		longitude:string,
		latitude: string
		generalSavings:
{
	compulsorySummaryId:number,
	compulsoryAmount:number, //10000
	voluntarySummaryId:number,
	voluntaryAmount:number //500
			},
			termSavings:[
				{
					summaryId:number,
					accountNo:string,
					Target:number,
					Amount:number //saving amount
}
],
loans:
[
	{
summaryId:number,
component:string,
due: number
Target:number,
RealizableAmount:number
}
],
}
}
]
}


