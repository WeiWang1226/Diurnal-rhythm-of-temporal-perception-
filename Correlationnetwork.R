# Set the working directory: modify the current directory or select the directory
## where data resides from the Session menu of Rstudio
setwd('~/Desktop/dissertation/Rcorr/correationnetwork')
getwd()
#install.packages("psych")
library(readr)
library(psych)
library(igraph)
#########-----------------------------------------------------------
#datta1<-read.csv('corrmatrix.csv',row.names=1,sep = ",",check.names=T)
dataa1 <- read_delim("corrmatrix.csv", delim = ";",
                   escape_double = FALSE, trim_ws = TRUE)
options(digits=4)
occor<-corr.test(dataa1,use="complete",method = "spearman",adjust="fdr",alpha = 0.05,minlength = 5)#spearman correlation test
occor.r = occor$r # get r of the correlation results
occor.p = occor$p # get p of the correlation results
write.csv(occor.p,file="~/Desktop/dissertation/Rcorr/correationnetwork/corrP.csv", quote =FALSE)
# The threshold value of the interaction relationship was determined(0.5),
## and the data that did not meet in the correlation R matrix were converted to 0
#occor.r[occor.p>0.05|abs(occor.r)<0.5] = 0 #
occor.p[occor.p>=0.05] = 0 ## first run this line, to find out all the pairs of p<0.05
#occor.r[abs(occor.r)<0.5] = 0 ## then comment last line,select the pairs of  r>=0.5
## have to check the results and put the results together, I did manually..
#occor.r[occor.p>=0.05] = 0
# creat igraph object
igraph = graph_from_adjacency_matrix(occor.p,mode="undirected",weighted=TRUE,diag=FALSE)

# Whether to remove the isolated vertices, according to their own experiment
#remove isolated nodes, but no isolated vertices were found in my resuts
#bad.vs = V(igraph)[degree(igraph) == 0]
#igraph = delete.vertices(igraph, bad.vs)

g<-igraph
##Extract the information in this igraph and build edges
V(g)##Extract the node
E(g)### extract edges
#---------------------####create-edgs/links----------------------------------------------------
#how to extract edges into variables？
p<-get.edgelist(g)###extract edges into lists
igraph.weight = E(igraph)$weight
value<-as.matrix(igraph.weight)##Convert it into a matrix and get the weight values of the edges
##Combine the edge with the corresponding value
link<-cbind(p,value)
colnames(link)<-c("source","target","value")#####Get the linked data
class(link)
link=as.data.frame(link)#####Convert the matrix to a data.frame
###Categorize positive and negative in "value"
m=link$value
m1<-as.numeric(as.character(m)) ##Convert factors first to text and then to numeric values
class(m1)
m1[m1>0] ="Postive correlation"#m>0 as "Positive correlation"
m1[m1<0]="Negative correlation"
m1
m2<-as.matrix(m1)##convert to matrix
link1<-cbind(link,m2)
colnames(link1)<-c("from","to","weight","type")#####get the names of each column
link11=as.data.frame(link1)#####transfer matrix to data.frame
link11
#-----------------------export edages---------------
write.csv(link11,file="~/Desktop/dissertation/Rcorr/linkmatrix4.csv", quote =FALSE)
##Edit link in Excel and import again
#---------------------####creat and export node----------------------------------------------------
#how to extract node into variables
get.vertex.attribute(g)###Extract the nodes and get list
node<-get.vertex.attribute(g)
node1<-as.data.frame(node) # generate all the nodes
nodesorts<-read.csv("nodesorts.csv",sep = ";",check.names=T) # this is the edited sorts for nodes
#class(nodesorts)
node2<-as.matrix(nodesorts)##transfer to matrix
#class(node2)
linknode<-cbind(node1,node2)## link the nodes and their sorts into one sheet
linknode1=as.data.frame(linknode) ## tranfer to frame, then save as new
write.csv(linknode1,file="~/Desktop/dissertation/Rcorr/node2.csv", quote =FALSE)
####--------------------------------------------------------------------------------------


##################—————————PLOT———————————————————————————————————————————————————————————————————————
#----------------------------------------
##Edit link/node in Excel and import it (prepare linkmatrix.csv)------------
linkC1<-read.csv("linkmatrix3.csv",row.names=1,sep = ";",check.names=T)
class(linkC1)
##prepare node2.csv, which is the sorts for nodes, for mark shapes and corlors for nodes-----
nodeC<-read.csv("node2.csv",row.names=1,check.names=T)
#---------create an igraph object-----plotting-----------
net <- graph_from_data_frame(d=linkC1, vertices=nodeC, directed=T)
#########------------------------custom graphics-----------------------------
# Generate colors based on media type
colrs <- c("#9ECAE1", "#BAE4B3", "gold")
V(net)$color <- colrs[V(net)$sorts1]

#set the size of nodes as 15
V(net)$size <-15
# We could also use the audience size value:use the value to set the size
#V(net)$size <- V(net)$sizein1*3

# Set edge width based on weight
E(net)$width <- E(net)$weight/5
#change arrow size and edge color:
E(net)$arrow.size <-0###the size of arrows

#opar <- par(mfrow=c(1,2))###9 pictures per canvas
#par(opar)##reset as one graph
#dev.off()
par(mar = c(1, 1, 1, 1))
par(mfrow=c(2,1))
##set the style as Times New Roman
#windowsFonts(A = windowsFont("Times New Roman"))
##vertex.label.font，3 is italic，4 is italic and bold
plot(net, edge.color=c("red3", "steelblue")[(E(net)$type=="Negative correlation")+1],
     layout=layout_in_circle, edge.curved=0.00001,vertex.frame.color="white",
     vertex.label.cex=0.8,vertex.label.color="black",vertex.label.dist=2.5,vertex.label.font=2, vertex.label.degree=pi ,family="A",
     vertex.shape=c("square","circle")[(V(net)$sorts2=="C")+1],main="Correlation Network")
legend("topright",bty="n",horiz=F,
       inset=0.05,c("r ≤ -0.5, p ≥ 0.05","r ≤ -0.5, p < 0.05","r ≥ 0.5, p ≥ 0.05","r ≥ 0.5, p < 0.05"),
       lty=c(1,1,1,1),lwd=c(1,3,1,3),col=c("steelblue","steelblue","red3","red3"))



##-------
plot(g, layout=layout_on_sphere)##3D，has too much overlapped points
plot(g1, layout=layout_with_dh)
plot(g1, layout=layout_in_circle)##circle is better to see
plot(g1, layout=layout_randomly)
plot(g1, layout=layout_with_graphopt)
