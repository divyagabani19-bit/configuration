##Problems during runtime
	#error:	PostgreSQL: no viable alternative at input 'NOT' [SQL_SYNTAX]
		file:UserRepository.java(line:37) 
	sol:	'NOT' replace by '<>'	


##Errors during runtime 

	#error:	org.hibernate.tool.schema.spi.CommandAcceptanceException: Error executing DDL "alter table if exists Subscription add column price float8 not null" via JDBC Statement
		Caused by: org.postgresql.util.PSQLException: ERROR: column "price" of relation "subscription" contains null values
	solution:	file: Subscription.java
			line : 69	private double price;
			// alter table in pgadmin

	#error:	org.hibernate.tool.schema.spi.CommandAcceptanceException: Error executing DDL "alter table if exists Subscription add column sessioncount int4 not null" via JDBC Statement
		Caused by: org.postgresql.util.PSQLException: ERROR: column "sessioncount" of relation "subscription" contains null values
	solution:	file: Subscription.java
			line : 73	private int sessioncount;
			// alter table in pgadmin				

##Errors during compile time(mvn clean compile)

	#error: [ERROR] /home/xrstudio/Divya_work/Projects/MoneyExpensesBackend/src/main/java/com/moneyexpense/apierror/ApiError.java:[71,29] constructor ApiValidationError in class 
		  required: java.lang.String,java.lang.String
		  found:    java.lang.String,java.lang.String,java.lang.Object,java.lang.String
		  reason: actual and formal argument lists differ in length
	solution : #Lombok annotation processing is NOT working properly during Maven build.	
		file: ApiValidationError.java 
		fixed by: Remove @AllArgsConstructor and explicitly define both constructors:
	
	#error: [ERROR] /home/xrstudio/Divya_work/Projects/MoneyExpensesBackend/src/main/java/com/moneyexpense/service/TransactionService.java:[323,24] constructor TransactionListResponse in class
		  required: no arguments
		  found:    java.util.List<com.moneyexpense.model.Transaction>,java.util.List<com.moneyexpense.model.AccountTransaction>	
	solution : #Lombok annotation processing is NOT working properly during Maven build.	
		file: TransactionListResponse.java 
		fixed by: Remove @AllArgsConstructor and explicitly define both constructors:
	
	#error: [ERROR] Failed to execute goal org.apache.maven.plugins:maven-compiler-plugin:3.10.1:compile (default-compile) on project springboot-java-template: Fatal error compiling: java.lang.ExceptionInInitializerError: com.sun.tools.javac.code.TypeTag :: UNKNOWN -> [Help 1]
	solution : Changed in java build path (if you see JRE Execution JRE_SE-1.8 do JRE_SE-17 )
			upgrade maven from 3.6.0 to 3.9.x
	
	#error: [ERROR] /home/xrstudio/Divya_work/Projects/MoneyExpensesBackend/src/main/java/com/moneyexpense/service/TransactionService.java:[129,46] cannot find symbol 
		symbol:method builder()  location: class com.moneyexpense.model.Transaction
	solution :if builder not found than add in pom.xml 
		<dependency>
			<groupId>org.projectlombok</groupId>
			<artifactId>lombok</artifactId>
			<version>1.18.34</version> // make this latest
			<scope>provided</scope>
		</dependency>
		
		Add this plugin 
		<plugin>
			<groupId>org.apache.maven.plugins</groupId>
			<artifactId>maven-compiler-plugin</artifactId>
			<version>3.11.0</version>
			<configuration>
				<release>17</release>
			</configuration>
		</plugin>
 
##Code changes: 				
					
	#Format & Save_Actions			
		Use Spring Boot Formatter XML
		java -> editor ->save actions

	#TODO:: @Query correction removed ?1 
		Repository files : AccountRepository.java

	#TODO:: Remove nullcheck
		#TODO:: In findOrCreate  Add OrElse(creation_logic) && 'Into Entity : creation logic(Constructor || method from() )' 
			file: DeviceInfoService		Method:saveOrUpdateDeviceInfo(line:73)
			file: UserService		Method:googleTokenVerify(line:350)  || appletokenVerify(line:195)
			file: LeaderboardService	Method:addOrCreateLeaderboardData(line:50)  
			file: subscriptionService	Method:storeSubscriptionIfNotExists(line:319)

		#TODO:: In throw EntityNotFoundException Multiple time use throw
			file: SubscriptionPlanService	Method:updateSubscriptionPlan(line:61)
			
	#TODO:: Use @Transactional at service level include two or more DB operations
				
##Have to learn:
	# App startup , restadvice,swagger,WebMvcConfig
	# web config at controller, @Api
	# Utils.java

##Learned Topics:
	# custom @Exception handler
	# basic of swagger ui(@Api,@ApiOperation,@ApiParam,@ApiModelProperty)
	# @Transactional for multiple DB operations
	# @Modifying with @Transactional
	# @PostConstruct for doing task after bean initialization
	# @PrePersist triggered before insert && @PreUpdate before update
	# @EnableAsync  for background task && @EnableScheduling for autocall by timer(cron)
	# Entity mapping(@OneToMany) || Managed via relation
	# basic values mapping || auto managed by Foreign key use : Collection(@Elementcollection , @JoinColumn)
	
	
	
				
