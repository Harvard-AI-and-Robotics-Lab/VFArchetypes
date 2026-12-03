
### convert field locations to matrix indices (24-2 patterns):
indices = rbind(
	cbind(1, 4:7),
	cbind(2, 3:8),
	cbind(3, 2:9),
	cbind(4, 1:9),
	cbind(5, 1:9),
	cbind(6, 2:9),
	cbind(7, 3:8),
	cbind(8, 4:7))
### same for 30-2 patterns:
indices30 = rbind(
	cbind(1, 4:7),
	cbind(2, 3:8),
	cbind(3, 2:9),
	cbind(4, 1:10),
	cbind(5, 1:10),
	cbind(6, 1:10),
	cbind(7, 1:10),
	cbind(8, 2:9),
	cbind(9, 3:8),
	cbind(10, 4:7))
### same for 10-2 patterns:
indices10 = rbind(
	cbind(1, 5:6),
	cbind(2, 3:8),
	cbind(3, 2:9),
	cbind(4, 2:9),
	cbind(5, 1:10),
	cbind(6, 1:10),
	cbind(7, 2:9),
	cbind(8, 2:9),
	cbind(9, 3:8),
	cbind(10, 5:6))


### field locations on a regular coordinate system:
locations = indices[,2:1]
locations[,2] = 9-locations[,2]

### field locations on a regular coordinate system with angle values in degree
### and origin at fixation:
angle.locations = locations
angle.locations[,1] =  angle.locations[,1] - 5.5
angle.locations[,2] =  angle.locations[,2] - 4.5
angle.locations = 6*angle.locations

### coordinates in angles for selected protocols:

# coordinates of 10-2 (right eye, from top left to bottom right):
c102tmp = c(1, 5, 7, 7, 9)
coordinates.10.2.x = unlist(sapply(-c(c102tmp, rev(c102tmp)), function(xleft) seq(xleft, -xleft, 2)))
coordinates.10.2.y = unlist(mapply(rep.int, seq(9, -9, -2), c(c102tmp+1, rev(c102tmp+1))))

# coordinates of 30-2 (right eye, from top left to bottom right):
coordinates.30.2.x = unlist(sapply(c(-seq(9, 27, 6), -27, -27, seq(-27,-9,6)), function(xleft) seq(xleft, -xleft, 6)))
coordinates.30.2.y = c(rep(27,4), rep(21,6), rep(15,8), rep(9,10), rep(3,10), rep(-3,10), rep(-9,10), rep(-15,8), rep(-21,6), rep(-27,4))

# coordinates of 30/60-1 (right eye, from top left to bottom right):
coordinates.60.1.x = c(seq(-36,36,12), seq(-48,48,12), -48, -36, -24, 24, 36, 48, rep(c(-60, -48, -36, 36, 48, 60), 3), -48, -36, -24, 24, 36, 48,  seq(-48,48,12), seq(-36,36,12))
coordinates.60.1.y = c(rep(48,7), rep(36,9), c(sapply(seq(24, -24, -12), function(x) rep(x, 6))), rep(-36,9), rep(-48,7))

# coordinates of 60-4 (right eye, from top left to bottom right):
coordinates.60.4.x = c(seq(-30,30,12), seq(-54,54,12), rep(c(seq(-54,-30,12), seq(30, 54, 12)), 4), rep(seq(-42,42,12), 2), seq(-18, 18, 12))
coordinates.60.4.y = c(rep(42,6), rep(30,10), rep(18,6), rep(6,6), rep(-6,6), rep(-18,6), rep(-30,8), rep(-42,8), rep(-54, 4))

qboxplot <- function(x, pos=1, outer.quantiles=c(0.02, 0.98), boxwidth=0.3, col="darkblue", mediancol="yellow", quantile.algorithm=8)
# quantile boxplot
{
	qtls = quantile(
		x, 
		probs=c(outer.quantiles[1], 0.25, 0.5, 0.75, outer.quantiles[2]),
		names=FALSE,
		type=quantile.algorithm)
	lines(c(pos, pos), c(qtls[1], qtls[5]), col=col)
	xleft = pos - boxwidth/2
	xright = pos + boxwidth/2
	lines(c(xleft, xright), c(qtls[1], qtls[1]), col=col)
	lines(c(xleft, xright), c(qtls[5], qtls[5]), col=col)
	rect(xleft, qtls[2], xright, qtls[4], col=col)
	lines(c(xleft, xright), c(qtls[3], qtls[3]), col=mediancol)
}

vf.boxplots <- function(dat, quartilescol = "darkgoldenrod", ylab="Thresholds", ...)
# boxplots of distributions at each location of a 24 degree (54 location) visual field
{
	qtls = quantile(dat, probs=c(0.02, 0.25, 0.5, 0.75, 0.98))
	plot(
		1, 1, 
		xlim=c(1, 9), 
		ylim=c(0, 8*50) + qtls[1], 
		type='n', 
		xlab="", 
		ylab=ylab, 
		axes=F, 
		frame.plot=T)
	axis(2, at=seq(0, 350, by=50) + qtls[3], labels=rep(qtls[3], 8))
	for(i in 0:7)
	{
		abline(h=i*50+qtls[3], col=quartilescol)
		abline(h=i*50+qtls[2], col=quartilescol, lty="dashed")
		abline(h=i*50+qtls[4], col=quartilescol, lty="dashed")
		abline(h=i*50+qtls[1], col=quartilescol, lty="dotted")
		abline(h=i*50+qtls[5], col=quartilescol, lty="dotted")
	}
	legend(
		x="topleft", 
		col=quartilescol, 
		bg = "white",
		lty=c("solid", "dashed", "dotted"), 
		legend=c(
			paste("global median:", qtls[3]), 
			paste("25%/75%: ", qtls[2], "/", qtls[4], sep=""),
			paste("2%/98%: ", qtls[1], "/", qtls[5], sep="")))
	for(i in 1:54)
	{
		row = indices[i, 1]
		col = indices[i, 2]
		yshift = (8-row)*50;
		qboxplot(dat[,i] + yshift, pos=col, ...)
	}
}

plotTDvalues <- function(tds, cex.tds=1, textcolor=function(x) "black", show.lines=T,   ...)
# plot TDs as numeric values;
# works for both 24-2 and 30-2
{
	tp = switch(paste(length(tds)),
		"52" = c(tds[1:25], NA, tds[26:33], NA, tds[34:52]),
		"74" = c(tds[1:35], NA, tds[36:44], NA, tds[45:74]),
		tds)
	
	tp[ifelse(length(tp)==54, 26, 36)] = NA
	tp[ifelse(length(tp)==54, 35, 46)] = NA
	inds = if(length(tp)== 54) indices else indices30
	
	op = par(mar=c(2, 1, 2, 2)+0.1)
	plot(
		inds[,2], 
		-inds[,1], 
		xlim=c(1, ifelse(length(tp)==54, 9.2, 10.2)),
		pch='.', 
		type='n', 
		xaxt='n', yaxt='n', 
		xlab="", ylab="",
		bty='n',
		...)
	if(show.lines)
	{
		abline(h=ifelse(length(tp)==54, -4.5, -5.5))
		abline(v=5.5)
	}
	for(i in 1:length(tp))
	{
		x = inds[i,2]
		y = -inds[i ,1]
		if(!is.na(tp[i]))
			text(x, y, tp[i], cex=cex.tds, col=textcolor(tp[i]))
	}
	par(op)
}

plot.vf.center.periphery.combined <- function(
	sensitivities, 
	cex.digits=1, 
	textcolor=function(x) "black", 
	...)
# plot sensitivities (as numbers) for VF combined of the
# protocols 30-2 and 30/60-1 [or 60-4] (as used in the retinitis pigmentosa studies);
# sensitivities: vector of the sensitivities 
#   composed of 76 (30-2) + 62 (30/60-1) [or 60 (60-4)] numerical values
# cex.digits: cex of the sensitivity digits
{
	coords60x = if(length(sensitivities) == 76+62) coordinates.60.1.x else coordinates.60.4.x
	coords60y = if(length(sensitivities) == 76+62) coordinates.60.1.y else coordinates.60.4.y
	
	op = par(mar=c(2, 1, 2, 2)+0.1)
	plot(
		coords60x, coords60y,
		type="n",
		xaxt='n', yaxt='n', 
		xlab="", ylab="",
		bty='n',
		...)
	mapply(
		function(x, y, sens)
			text(x, y, sens, cex=cex.digits, col=textcolor(sens)),
		c(coordinates.30.2.x, coords60x),
		c(coordinates.30.2.y, coords60y),
		sensitivities)
	par(op)
}

plot.vf.center.periphery.combined.interpolated <- function(
	sensitivities, 
	resolution = 256,
	color.pal=colorRampPalette(c("red", "blue", "darkblue", "black"), space = "Lab")(256),
	add.text = T,
	cex.digits=1, 
	textcolor=function(x) "gray", 
	...)
# as plot.vf.center.periphery.combined, but with interpolation by color
# requires akima package for interpolation
{
	require("akima")	# for interpolation
	coords60x = if(length(sensitivities) == 76+62) coordinates.60.1.x else coordinates.60.4.x
	coords60y = if(length(sensitivities) == 76+62) coordinates.60.1.y else coordinates.60.4.y
	xx = c(coordinates.30.2.x, coords60x)
	yy = c(coordinates.30.2.y, coords60y)
	int = interp(xx, yy, sensitivities, nx=resolution, ny=resolution)
	image(int, col = color.pal, ...)
	if(add.text)
		invisible(mapply(
			function(x, y, sens)
				text(x, y, round(sens), cex=cex.digits, col=textcolor(sens)),
			xx,
			yy,
			sensitivities))
}

plot.td.probabilities <- function(
	tdprob, 
	cex=2, 
	rectangle.color = "black", 
	rectangle.width = 0.16, 
	margins = c(2, 1, 2, 2)+0.1, 
	...)
# works for both 24-2 and 30-2
{
	tp = switch(paste(length(tdprob)),
		"52" = c(tdprob[1:25], NA, tdprob[26:33], NA, tdprob[34:52]),
		"74" = c(tdprob[1:35], NA, tdprob[36:44], NA, tdprob[45:74]),
		tdprob)
	
	tp[ifelse(length(tp)==54, 26, 36)] = NA
	tp[ifelse(length(tp)==54, 35, 46)] = NA
	inds = if(length(tp)== 54) indices else indices30
	
	op = par(mar=margins)
	plot(
		inds[,2], 
		-inds[,1], 
		pch='.', 
		type='n', 
		xaxt='n', yaxt='n', 
		xlab="", ylab="",
		bty='n',
		...)
	abline(h=ifelse(length(tp)==54, -4.5, -5.5))
	abline(v=5.5)
	plot005 <- function(x, y)
	{
		d = 0.08
		points(c(x-d, x-d, x+d, x+d), c(y-d, y+d, y-d, y+d), pch='.', cex=cex)
	}
	plot002 <- function(x, y)
	{
		d=0.04
		points(
			x + d*c(-2, 0, 2, -3, -1, -2, 0, -3, 1, -2, 2, -3, -1, 1, 0, 2, 1), 
			y + d*c(-4, -4, -4, -3, -3, -2, -2, -1, -1, 0, 0, 1, 1, 1, 2, 2, 3),
			pch='.', 
			cex=cex)
	}
	plot001 <- function(x, y)
	{
		d=0.04
		points(
			x + d*c(-3, -2, 0, 1, 2, -3, -2, -1, 1, 3, -1:3, -1, 0, 2, 3, -3, -2, 0, 1, -2:3, -3:-1, 1, -2, 1), 
			y + d*c(-4, -4, -4, -4, -4, -3, -3, -3, -3, -3, rep(-2, 5), rep(-1, 4), rep(0, 4), rep(1,6), rep(2, 4), 3, 3),
			pch='.', 
			cex=1.5*cex)
	}
	plot0005 <- function(x, y)
	{
		d = rectangle.width
		rect(x-d, y-d, x+d, y+d, col=rectangle.color, border=NA)
	}
	for(i in 1:length(tp))
	{
		x = inds[i,2]
		y = -inds[i ,1]
		if(!is.na(tp[i]))
			switch(paste(tp[i]), 
				"0.05" = plot005(x, y),
				"0.02" = plot002(x, y),
				"0.01" = plot001(x, y),
				"0.005" = plot0005(x, y),
				points(x, y, pch='.', cex=cex))
	}
	par(op)
}


plot.cluster <- function(
	cluster, 
	pattern=24, 
	exclude.locations="blindspot",
	exclude.symbol=4,
	annot.topleft=NULL,
	annot.bottomleft=NULL,
	annot.cex = 1.5,
	...)
{
	cluster.from.id <- function(id)
	{
		cluster = numeric(3)
		cluster[1] = floor(id/10000)
		cluster[2] = floor((id-10000*cluster[1])/100)
		cluster[3] = id - 10000*cluster[1] - 100*cluster[2]
		cluster
	}
	if(length(cluster)==1)
		cluster = cluster.from.id(cluster)
	probs = numeric(ifelse(pattern==24, 52, 74)) + 1
	probs[cluster] <- 0.005
	plot.td.probabilities(probs, rectangle.width=0.3, ...)
	add.if.76 = ifelse(pattern==24, 0, 1)
	if(is.character(exclude.locations) && exclude.locations=="blindspot")
		exclude.locations = list(c(8, 4+add.if.76), c(8, 5+add.if.76))
	if(!is.null(exclude.symbol))
		lapply(exclude.locations, function(loc) points(loc[1], -loc[2], pch=exclude.symbol))
	if(!is.null(annot.topleft))
		text(0.25, -1.25, annot.topleft, pos=4, cex=annot.cex)
	if(!is.null(annot.bottomleft))
		text(0.25, -(8+add.if.76), annot.bottomleft, pos=4, cex=annot.cex)
}

plot.cluster.set <- function(
	clusters, 
	stopatnumber = nrow(clusters), 
	plot.ncols = 10,
	plot.nrows = NULL,
	plot.annot.topleft.function = toString, 
	plot.annot.bottomleft.function = function(i) NULL, 
	globaltitle = NULL,
	globalannotright = NULL,
	zmin=0, 
	zmax=1-zmin, 
	color.ramp=colorRamp(c("darkred", "red", "blue", "darkblue"), space = "Lab"),
	color.clusters = TRUE,
	show.colorbar = color.clusters,
	titleheight = 0.2,
	...)
# plot set of clusters arranged in a data frame; 
#   first column: clusterid, second: frequency, third: stability;
#   color clusters according to stability (if color.clusters = TRUE)
# clusters: data frame of clusters, each row one cluster
# stopatnumber: stop plotting at this number (default: all clusters are plotted)
# plot.ncols: plot with plot.ncols columns
# plot.nrows: plot with plot.ncols rows
#  default: NULL (automatically calculated)
# plot.annot.topleft.function: function(i) that is given to any subplot i to create its 
#   top left annotation
# plot.annot.bottomleft.function: function(i) that is given to any subplot i to create its 
#   bottom left annotation (default: returns NULL)
# globaltitle: global title of the plot, set to NULL (default) to suppress global title
# globalannotright: annotation to the right of the global title (default: NULL)
# zmin, zmax: minimum/maximum for color calculation from stability
# color.ramp: color ramp
# color.clusters: if clusters are to be colored (default: TRUE, otherwise: black)
# show.colorbar: show a global colorbar (default: color.clusters)
# titleheight: height of the title relative to height of one row 
{
	plotindex = ifelse(is.null(globaltitle), 1, 2)
	nrows = ifelse(is.null(plot.nrows), ceiling(stopatnumber/plot.ncols), plot.nrows)
	layoutmatrix = rbind(
		rep(1, ifelse(is.null(globaltitle), 0, plot.ncols)),
		matrix(
			c(plotindex:(stopatnumber+plotindex-1), numeric(nrows * plot.ncols - stopatnumber)), 
			ncol=plot.ncols, 
			byrow=TRUE),
		rep(stopatnumber + plotindex, ifelse(show.colorbar, plot.ncols, 0)))
	layout(
		layoutmatrix, 
		heights=c(
			rep(titleheight, ifelse(is.null(globaltitle), 0, 1)), 
			rep(1, nrows), 
			rep(titleheight, ifelse(show.colorbar, 1, 0))))
	
	if(!is.null(globaltitle))
	{
		op <- par(mar=numeric(4))
		plot(c(0,1), c(0,1), type="n", axes=FALSE, ylab="", xlab="", xaxs="i")
		text(0.5, 1, globaltitle, font=2, cex=3, pos=1)
		if(!is.null(globalannotright))
			text(0.95, 0.55, globalannotright, cex=1.8, pos=2)
		par(op)
	}
	for(i in 1:stopatnumber)
	{
		color = if(color.clusters && !is.na(clusters[i, "stability"])) rgb(color.ramp((clusters[i, "stability"]-zmin)/(zmax-zmin)), maxColorValue = 255) else "black"
		plot.cluster(
			clusters[i, "clusterid"], 
			annot.topleft = plot.annot.topleft.function(clusters[i, "frequency"]),
			rectangle.color = color,
			...)
	}
	if(show.colorbar)
	{
		op <- par(mar=c(2, 0, 0, 0))
		plot(c(0,1), c(0,1), type="n", axes=FALSE, ylab="", xlab="")
		for(k in 1:256)
		{
			xleft = k/256-0.5/256 - 0.5/256
			rect(xleft, 0, xleft+1/256, 1, col=rgb(color.ramp((k-1)/255), maxColorValue = 255), border=NA)
		}
		axis(1, at=c(0, 0.5, 1), labels=round(c(zmin, (zmin+zmax)/2, zmax), 3), cex.axis=1.5)
		par(op)
	}
}



plotfield.normalized <- function(
	eigenfields, 
	component = 1,
	main.title=main.title,
	zmin=-max(abs(c(min(eigenfields), max(eigenfields)))), 
	zmax=max(abs(c(min(eigenfields), max(eigenfields)))), 
	color.pal=colorRampPalette(c("red", "white", "blue"), space = "Lab")(256),
	show.colorbar = TRUE,
	topleftannotation = NULL,
	bottomleftannotation = NULL,
	labelcex = 2,
	...)
{
	v = eigenfields[, component]
	# choose dimensions according to protocol guessed from length of v:
	if(length(v) == 68) # 10-2
	{
		nx = 10
		ny = 10
		inds = indices10
	} else {	# 24-2
		nx = 9
		ny = 8
		inds = indices
	}
	include.blindspot = length(v) != 52	# if locations of blind spot are included
	m = matrix(rep(NA, ny*nx), ncol=ny)
	i.v = 1:length(v)
	i.mat = if(include.blindspot) i.v else c(i.v[c(-26, -35)], 53, 54)
	# rotate the matrix 90 degree counter-clockwise (for function image()):
	for(i in i.v)
		m[inds[i.mat[i], 2], ny+1-inds[i.mat[i], 1]] = v[i]
	
	op = par(mar=c(2, 2, 2, 2)+0.1,xpd=T)
	image(
		y = 1:ny,
		z = m, 
		zlim=c(zmin, zmax), 
		ylim=c(ifelse(show.colorbar, -0.5, 0), ny+0.5),
		col=color.pal, 
		axes=FALSE,
		xlab="", ylab="",
		...)
	# mark blind spot:
	title(main=main.title,cex.main=labelcex)
	# mark blind spot:
	if(!include.blindspot)
	  rect(7.3/9, 3.5, 8.4/9, 5.48, col='gray')
	# annotate:
	if(!is.null(topleftannotation))
	  text(0.38, -0.1, labels=topleftannotation, cex=labelcex, pos=4)
	if(!is.null(bottomleftannotation))
	  text(-0.05, 0.9, labels=bottomleftannotation, cex=labelcex, pos=4)
	# color bar:
	if(show.colorbar)
	{
	  for(k in 1:256)
	  {
	    xleft = k/256-0.5/256
	    rect(xleft, -0.25, xleft+1/256, 0.25, col=color.pal[k], border=NA)
	  }
	  axis(1, at=c(0, 0.5, 1), labels=round(c(zmin, (zmin+zmax)/2, zmax), 3))
	}
	par(op)
}
# example call:
# for(i in 1:54)
# {
# 	plotfield.normalized(
# 		eigenfields, 
# 		i,
# 		main=sprintf("PC %i   (%.1f%% variance)", i, proportion.variance[i]))
# }

plot.vf <- function(vec, ...)
# wrapper for plotfield.normalized, but for a single VF stored in vector vec
{
	plotfield.normalized(as.matrix(vec, ncol=1), ...)
}

plotComponentMatrix <- function(
	componentmatrix, 
	ncomp = ncol(componentmatrix), 
	plot.ncols = 5,
	plot.nrows = NULL,
	plot.annot.topleft.function = toString, 
	plot.annot.bottomleft.function = function(i) NULL, 
	globaltitle = sprintf("k = %i", ncol(componentmatrix)),
	globalannotright = NULL,
	zmin=-ceiling(max(abs(c(min(componentmatrix), max(componentmatrix))))), 
	zmax=-zmin, 
	color.pal=colorRampPalette(c("red", "white", "blue"), space = "Lab")(256),
	td.probabilities = FALSE,
	show.colorbar = !td.probabilities,
	titleheight = 0.2,
	...)
# plot all components (e.g. eigenfields, archetypes, etc.) together
# componentmatrix: matrix the columns of which contain the components
# ncomp: plot ncomp of these components (default: all)
# plot.ncols: plot components in matrix with plot.ncols columns
# plot.nrows: plot components in matrix with plot.ncols rows
#  default: NULL (automatically calculated)
# plot.annot.topleft.function: function(i) that is given to any subplot i to create its 
#   top left annotation
# plot.annot.bottomleft.function: function(i) that is given to any subplot i to create its 
#   bottom left annotation (default: returns NULL)
# globaltitle: default: k = ncomp; set to NULL to suppress global title
# globalannotright: annotation to the right of the global title (default: NULL)
# zmin, zmax, color.pal: see plotfield.normalized
# td.probabilities: plot TD probability symbols instead of TD colors
# show.colorbar: show a global colorbar (default: !td.probabilities)
# titleheight: height of the title relative to height of one row 
{
	#op <- par(mfrow=c(ceiling(ncomp/plot.ncols), plot.ncols))
	plotindex = ifelse(is.null(globaltitle), 1, 2)
	nrows = ifelse(is.null(plot.nrows), ceiling(ncomp/plot.ncols), plot.nrows)
	layoutmatrix = rbind(
		rep(1, ifelse(is.null(globaltitle), 0, plot.ncols)),
		matrix(
			c(plotindex:(ncomp+plotindex-1), numeric(nrows * plot.ncols - ncomp)), 
			ncol=plot.ncols, 
			byrow=TRUE),
		rep(ncomp + plotindex, ifelse(show.colorbar, plot.ncols, 0)))
	layout(
		layoutmatrix, 
		heights=c(
			rep(titleheight, ifelse(is.null(globaltitle), 0, 1)), 
			rep(1, nrows), 
			rep(titleheight, ifelse(show.colorbar, 1, 0))))
	
	if(!is.null(globaltitle))
	{
		op <- par(mar=numeric(4))
		plot(c(0,1), c(0,1), type="n", axes=FALSE, ylab="", xlab="", xaxs="i")
		text(0.5, 1, globaltitle, font=2, cex=3, pos=1)
		if(!is.null(globalannotright))
			text(0.95, 0.55, globalannotright, cex=1.8, pos=2)
		par(op)
	}
	for(i in 1:ncomp)
	{
		if(td.probabilities)
			plot.td.probabilities(componentmatrix[, i], ...)
		else
			plotfield.normalized(
				componentmatrix, 
				i,
				topleftannotation=plot.annot.topleft.function(i),
				bottomleftannotation=plot.annot.bottomleft.function(i),
				show.colorbar = FALSE,
				zmin, zmax, 
				color.pal, 
				...)
	}
	if(show.colorbar)
	{
		op <- par(mar=c(2, 0, 0, 0))
		plot(c(0,1), c(0,1), type="n", axes=FALSE, ylab="", xlab="")
		for(k in 1:256)
		{
			xleft = k/256-1/256
			rect(xleft, 0, xleft+1/256, 1, col=color.pal[k], border=NA)
		}
		axis(1, at=c(0, 0.5, 1), labels=round(c(zmin, (zmin+zmax)/2, zmax), 3), cex.axis=1.5)
		par(op)
	}
}


plotComponentMatrixRevised <- function(
  componentmatrix, 
  ncomp = ncol(componentmatrix), 
  MD.vector,
  PSD.vector,
  at.num,
  sprintf.content,
  plot.ncols = 5,
  plot.nrows = NULL,
  plot.annot.topleft.function = toString, 
  plot.annot.bottomleft.function = function(i) NULL, 
  globaltitle = sprintf("k = %i", ncol(componentmatrix)),
  globalannotright = NULL,
  zmin=-ceiling(max(abs(c(min(componentmatrix), max(componentmatrix))))), 
  zmax=-zmin, 
  color.pal=colorRampPalette(c("red", "white", "blue"), space = "Lab")(256),
  td.probabilities = FALSE,
  show.colorbar = !td.probabilities,
  titleheight = 0.2,
  ...)
# plot all components (e.g. eigenfields, archetypes, etc.) together
# componentmatrix: matrix the columns of which contain the components
# ncomp: plot ncomp of these components (default: all)
# plot.ncols: plot components in matrix with plot.ncols columns
# plot.nrows: plot components in matrix with plot.ncols rows
#  default: NULL (automatically calculated)
# plot.annot.topleft.function: function(i) that is given to any subplot i to create its 
#   top left annotation
# plot.annot.bottomleft.function: function(i) that is given to any subplot i to create its 
#   bottom left annotation (default: returns NULL)
# globaltitle: default: k = ncomp; set to NULL to suppress global title
# globalannotright: annotation to the right of the global title (default: NULL)
# zmin, zmax, color.pal: see plotfield.normalized
# td.probabilities: plot TD probability symbols instead of TD colors
# show.colorbar: show a global colorbar (default: !td.probabilities)
# titleheight: height of the title relative to height of one row 
{
  #op <- par(mfrow=c(ceiling(ncomp/plot.ncols), plot.ncols))
  plotindex = ifelse(is.null(globaltitle), 1, 2)
  nrows = ifelse(is.null(plot.nrows), ceiling(ncomp/plot.ncols), plot.nrows)
  layoutmatrix = rbind(
    rep(1, ifelse(is.null(globaltitle), 0, plot.ncols)),
    matrix(
      c(plotindex:(ncomp+plotindex-1), numeric(nrows * plot.ncols - ncomp)), 
      ncol=plot.ncols, 
      byrow=TRUE),
    rep(ncomp + plotindex, ifelse(show.colorbar, plot.ncols, 0)))
  layout(
    layoutmatrix, 
    heights=c(
      rep(titleheight, ifelse(is.null(globaltitle), 0, 1)), 
      rep(1, nrows), 
      rep(titleheight, ifelse(show.colorbar, 1, 0))))
  
  if(!is.null(globaltitle))
  {
    op <- par(mar=c(0,0,0,0))
    plot(c(0,1), c(0,1), type="n", axes=FALSE, ylab="", xlab="", xaxs="i")
    text(0.5, 1, globaltitle, font=2, cex=2, pos=1)
    if(!is.null(globalannotright))
      text(0.95, 0.55, globalannotright, cex=2, pos=2)
    par(op)
  }
  for(i in 1:ncomp)
  {
    if(td.probabilities)
      plot.td.probabilities(componentmatrix[, i], ...)
    else
      plotfield.normalized(
        componentmatrix, 
        i,
        main.title=sprintf("MD: %.1f dB AT %i: %.2f", MD.vector[i],at.num, PSD.vector[i]),
        topleftannotation=plot.annot.topleft.function(paste("VF",i,sep=" ")),
        # bottomleftannotation=plot.annot.topleft.function(paste("MD:",i,"dB",sep=" ")),
        show.colorbar = FALSE,
        zmin, zmax, 
        color.pal, 
        ...)
  }
  if(show.colorbar)
  {
    op <- par(mar=c(2, 0, 0, 0))
    plot(c(0,1), c(0,1), type="n", axes=FALSE, ylab="", xlab="")
    for(k in 1:256)
    {
      xleft = k/256-1/256
      rect(xleft, 0, xleft+1/256, 1, col=color.pal[k], border=NA)
    }
    axis(1, at=c(0, 0.5, 1), labels=paste(round(c(zmin, (zmin+zmax)/2, zmax), 3),"dB"), cex.axis=2)
    par(op)
  }
}

plotComponents <- function(
  compobject, 
  add.rss=FALSE, 
  add.weight.percentage=FALSE, 
  globalannotright=NULL, 
  plot.annot.bottomleft.function = function(i) NULL,
  ...)
  # as plotComponentMatrix, but for objects storing the components, such as archetype objects
  # currently only archetype and nmf objects supported
{
  componentmatrix = 
    if("A" %in% names(compobject)) 
      t(ics$A)
  else
    switch(attributes(compobject)$class,
           archetypes = t(compobject$archetypes),
           NMFfit = t(coef(compobject)),
           stop("unkown object given as first argument"))
  if(add.rss)	# currently only for archetypes
  {
    if(attributes(compobject)$class == "archetypes")
    {
      require("archetypes")
      globalannotright=sprintf(
        "RSS/(number of samples): %.5f", 
        archetypes::rss(compobject, type="global"))
    }
    else stop("not yet implemented")
  }
  if(add.weight.percentage)	# currently only for archetypes
  {
    if(attributes(compobject)$class == "archetypes")
      
    {
      
      # x=compobject$alphas
      # winner=apply(x,1,which.max)
      # percentages = 100*table(winner)/sum(table(winner))
      # order.index=order(-percentages)
      # percentages=percentages[order.index]
      
      weightsums = colSums(compobject$alphas)
      percentages = 100*weightsums/sum(weightsums)
      order.index=order(-percentages)
      percentages=percentages[order.index]
      
      plot.annot.bottomleft.function <- function(i) sprintf("%.2g%%", percentages[i])
    }
    else stop("not yet implemented")
  }
  componentmatrix=componentmatrix[, order.index]
  plotComponentMatrix(
    componentmatrix, 
    globalannotright=globalannotright, 
    plot.annot.bottomleft.function = plot.annot.bottomleft.function,
    ...)
}




filter.correlation.distances <- function(corrmat, filter.distances=c(0, sqrt(2)))
# see plotVFCorrelations
{
	distances = apply(corrmat, 1, function(x) sqrt(sum((locations[x[1],] - locations[x[2],])**2)))
	corrmat[filter.distances[1] <= distances && distances <= filter.distances[2],]
}


plotVFCorrelations <- function(
	corrmat, 
	colorrange = c(-1, 1),
	color.pal=colorRampPalette(c("darkred", "red", "white", "blue", "darkblue"), space = "Lab")(256), 
	show.colorbar=TRUE, 
	arrowheads=TRUE,
	adjust.lwd = TRUE,
	plot.largest.last = TRUE,
	filter.distances = NULL,
	...)
# plot correlations of VF locations as arrows between the respective locations;
# corrmat: matrix each row of which contains c(VF.index.from, VF.index.to, correlation),
#   where VF index refers to a number between 1 and 54
# colorrange: range of colorbar (default: c(-1, 1))
# arrowheads: whether or not to display arrow heads (default: TRUE)
# filter.distances: if filter.distances=c(x, y), plot only correlations of locations 
#   with eucledian distance d with x<=d<=y;
#   e.g. filter.distances=c(0, sqrt(2)) plots only direct neighbors (horizontal, vertical, and diagonal);
#   defaults to NULL, i.e. all correlations are plotted
{
	coefforder = order(corrmat[,3], decreasing=!plot.largest.last)	# looks better in plot to draw greatest last
	dat = corrmat[coefforder,]
	if(!is.null(distance.cutoff))
	{
		dat = filter.correlation.distances(dat, filter.distances)
	}
	colorvector = color.pal[as.numeric(cut(c(colorrange, dat[,3]), breaks = 256))]
	cv = colorvector[-(1:2)]
	
	plotCorr <- function(from, to, ...)
	{
		fromx = locations[from, 1]
		fromy = locations[from, 2]
		tox = locations[to, 1]
		toy = locations[to, 2]
		arrows(
			fromx, fromy, 
			tox, toy, 
			angle=15, 
			length=ifelse(arrowheads, 0.1, 0), 
			code=3, 
			...)
	}

	plot(
		locations, 
		xaxt="n", yaxt="n", 
		xlab="", ylab="", 
		xlim=c(1, 9 + ifelse(show.colorbar, 0.5, 0)),
		bty = "n",
		...)
	for(i in 1:length(cv))
	{
		plotCorr(dat[i, 1], dat[i, 2], col=cv[i], lwd=ifelse(adjust.lwd, 3*abs(dat[i, 3]), 1))
	}

	if(show.colorbar)
	{
		for(k in 1:256)
		{
			ybottom = 7*(k-1)/256 + 1
			ytop = ybottom+7/256
			rect(9.5, ybottom, 10, ytop, col=color.pal[k], border=NA)
		}
		axis(4, at=seq(1, 8, length=5), labels=seq(colorrange[1], colorrange[2], length=5))
	}
}


hfatif2vfplotmatrix <- function(filename)
# reads HFA exported tif file (filename) and extracts the black/white plot of the VF
# as a matrix
# requires library rtiff
{
	require("rtiff")
	if(!file.exists(filename))
	{
		newfilename = sub(",_", "__", filename)
		warning(paste("filename", filename, "does not exist. Trying instead:", newfilename, "\n"))
		filename = newfilename
	}
	pixmap = readTiff(filename)
	# all three channels are equal, so we can choose the blue channel, for instance:
	pixmap@blue[588:1400, 1342:2060]
}

plotHFAVF <- function(filename, mar=c(0,0,0,0)+0.1, rotateOS = TRUE,  ...)
# plots the HFA VF
# mar: plot margin
# rotateOS: rotate left eyes to right eye format (if filename contains _OS_)
{
	mat = hfatif2vfplotmatrix(filename)
	if(rotateOS && grepl("_OS_", filename))
		mat = mat[, ncol(mat):1]
	op = par(mar=mar)
	# library rtiff overloads the generic plot function - but this is very inefficient:
	# plot(mat, ...)
	ww = which(mat==0, arr.ind=T)
	plot(ww[,2], max(ww[,1]) - ww[,1], pch=".", asp=1, axes=F, ann=F, ...)
	par(op)
}

plot.blind.spot.region <- function(
	by.object, 
	colpal = colorRampPalette(c("yellow", "red", "blue", "black"))(255),
	colorbar=TRUE, 
	colorbar.label.function = function(x) round(x, digits=1),
	asp = 1,
	...)
# blot region around blind spot of VF, colored according to some factor
# by.object: object returned by "by". Column and row names contain
# y and x values of blind spot, matrix entries contain values to be plotted
# in color
{
	xx = as.numeric(rownames(by.object))
	yy = as.numeric(colnames(by.object))
	
	margins = par("mar")
	op = par(mar=c(margins[1:3], ifelse(margins[4]<3.1, 3.3, margins[4])))
	xrange = c(min(xx), max(xx) + ifelse(colorbar, 1.5, 0))
	yrange = c(min(yy)-0.7, max(yy)+0.7)
	plot(
		0, 0, 
		xlim=xrange, 
		ylim=yrange, 
		xlab = "blind spot x location (degree)",
		ylab = "blind spot y location (degree)",
		type="n", 
		asp=asp, 
		...)
	
	# colors:
	colrs = colpal[as.numeric(cut(by.object, breaks = length(colpal)))]
	counter = 1
	for(y in yy)
	{
		for(x in xx)
		{
			points(x, y, pch=19, col=colrs[counter], cex=2)
			counter <- counter + 1
		}
	}
	
	if(colorbar)
	{
		zlim = range(by.object, na.rm=T)
		from = yrange[1]
		to = yrange[2]
		ncol=length(colpal)
		posy = seq(from, to, length=ncol)
		xleft = xrange[2]+0.14
		xright = xleft+1
		for(i in 1:ncol)
			rect(xleft, posy[i], xright, posy[i+1], col=colpal[i], border=NA)
		#lines(c(xleft, xleft), c(from, to))
		rect(xleft, from, xright, to)
		
		labs = lapply(seq(zlim[1], zlim[2], length=5), colorbar.label.function)
		axis(
			side=4, 
			at=seq(from, to, length=5), 
			labels = do.call(expression, labs),
			las = 2)
	}
	
	par(op)
}









