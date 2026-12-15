Option Bulk Upload (Regular)

Method: Post
Url: https://upakul.coastbd.net:802/api/v1/collection/bulk

Request:{
		[
		{
			officeId:int
			groupId:int,
			memberId:int,
transactionDate:date,
collectionType:string
sourceBy:string=”M” // For Mobile App
			compulsorySavingSummaryId:long,
			compulsorySavingCollectionAmount:int,
			compulsorySavingRefund:int,
			volunteerSavingSummaryId:long,
			volunteerSavingCollectionAmount:int,
			volunteerSavingRefund:int,
			loan:
[
	{
	loanSummaryId:number,
	loanCollectionAmount:int,
	loanRebateAmount:int
}
]
dps: [
	{
		dpsSummaryId:number,
		dpsCollectionAmount:number,
		dpsRefund:number
}
],
fdr: [
	{
		fdrSummaryId:number,
		fdrCollectionAmount:number,
		fdrRefund:number
}
]
}
]
	

}


Response:[
	{
	memberId:
	Message:
	statuscode:
},
{
	memberId:
	Message:
	statuscode:
}
]

Option Live collection (Regular/ Irrigular)

Single (for live collection)
https://upakul.coastbd.net:802/api/v1/collection/single
Request:{
		
		{
			officeId:int
			groupId:int,
			memberId:int,
transactionDate:date,
collectionType:string
sourceBy:string=”M” // For Mobile App
			compulsorySavingSummaryId:long,
			compulsorySavingCollectionAmount:int,
			compulsorySavingRefund:int,
			volunteerSavingSummaryId:long,
			volunteerSavingCollectionAmount:int,
			volunteerSavingRefund:int,
			loan:
[
	{
	loanSummaryId:number,
	loanCollectionAmount:int,
	loanRebateAmount:int
}
]
dps: [
	{
		dpsSummaryId:number,
		dpsCollectionAmount:number,
		dpsRefund:number
}
],
fdr: [
	{
		fdrSummaryId:number,
		fdrCollectionAmount:number,
		fdrRefund:number
}
]
}

	

}


