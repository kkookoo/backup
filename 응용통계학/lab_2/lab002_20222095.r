mydata = read.table("data.txt")

X = as.integer(mydata[[2]] / 5000)
Y = as.integer(mydata[[3]] / 5000)

print(as.integer(range(X)))
print(as.integer(mean(X)))
print(as.integer(var(X)))
print(as.integer(sd(X)))
print(as.integer(min(X)))
print(as.integer(max(X)))

print(length(Y))
Y = Y[Y != 0]
print(length(Y))

print(min(Y))
print(max(Y))

step <- as.integer((max(Y) - min(Y)) / 8)
print(step)


breaks = seq(min(Y), max(Y) + step, by = step)
Y.freq = table(cut(Y, breaks = breaks, right = FALSE))
Y.freq = Y.freq[Y.freq > 0]
print(cbind(Y.freq))

bmp(file = "aa.bmp")
hist(Y, breaks = breaks, col = "lightgray", xlab = "High", ylab = "Count", main = "Frequency", right = FALSE)
invisible(dev.off())

bmp(file = "bb.bmp")
plot(mydata[1:100, 4], mydata[1:100, 5], xlab = "High", ylab = "Low", main = "Scatter")
invisible(dev.off())