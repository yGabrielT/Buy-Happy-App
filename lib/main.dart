import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

void main() {
  runApp(const BuyHappyApp());
}

class BuyHappyApp extends StatelessWidget {
  const BuyHappyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Buy Happy',
      theme: ThemeData(
        primarySwatch: Colors.deepOrange,
        scaffoldBackgroundColor: const Color(0xFFF7F7F7),
        fontFamily: 'Poppins',
      ),
      home: const HomePage(),
    );
  }
}

class Review {

  final String name;

  final int rating;

  final double trust;

  final String comment;

  Review({

    required this.name,

    required this.rating,

    required this.trust,

    required this.comment,
  });

  factory Review.fromJson(
      Map<String, dynamic> json) {

    return Review(

      name: json["nome"] ?? "",

      rating: int.tryParse(
        json["estrelas"].toString(),
      ) ?? 0,

      trust: double.tryParse(
        json["score"].toString(),
      ) ?? 0,

      comment: json["descricao"] ?? "",
    );
  }
}

class Product {

  final String name;

  final String category;

  final String description;

  final double price;

  final double rating;

  final int reviews;

  final String image;

  final List<Review> comments;

  Product({

    required this.name,

    required this.category,

    required this.description,

    required this.price,

    required this.rating,

    required this.reviews,

    required this.image,

    required this.comments,
  });

  factory Product.fromJson(
      Map<String, dynamic> json) {

    return Product(

      name: json["nome"] ?? "",

      category: json["categoria"] ?? "",

      description: json["descricao"] ?? "",

      price: double.tryParse(
        json["preco"]?.toString() ?? "0",
      ) ?? 0,

      rating: double.tryParse(
        json["avaliacao"]?.toString() ?? "0",
      ) ?? 0,

      reviews: int.tryParse(
        json["totalAvaliacoes"]?.toString() ?? "0",
      ) ?? 0,

      image:
          json["imagens"] != null &&
                  json["imagens"].length > 0
              ? "http://localhost:8080/BuyHappy/${Uri.encodeFull(
                  json["imagens"][0]
                      .replaceAll("\\", "/"),
                )}"
              : "https://via.placeholder.com/300x300.png?text=Produto",

      comments:
          json["comments"] != null
              ? (json["comments"] as List)
                  .map(
                    (reviewJson) =>
                        Review.fromJson(reviewJson),
                  )
                  .toList()
              : [],
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() =>
      _HomePageState();
}

class _HomePageState
    extends State<HomePage> {

  List<Product> products = [];

  bool loading = true;

  String selectedCategory = "Todos";

  @override
  void initState() {
    super.initState();

    buscarProdutos();
  }

  Future<void> buscarProdutos() async {

    try {

      final response = await http.get(
        Uri.parse(
          "http://localhost:8080/BuyHappy/ControleProduto",
        ),
      );

      if (response.statusCode == 200) {

        List dados =
            jsonDecode(response.body);

        List<Product>
            produtosConvertidos =
            dados.map((json) {

          return Product.fromJson(json);

        }).toList();

        setState(() {

          products = produtosConvertidos;

          loading = false;

        });

      } else {

        print(
          "Erro: ${response.statusCode}",
        );
      }

    } catch (e) {

      print("Erro conexão: $e");

    }
  }

  @override
  Widget build(BuildContext context) {

    List<Product> filteredProducts =
        selectedCategory == "Todos"
            ? products
            : products.where(
                (p) =>
                    p.category.toLowerCase() ==
                    selectedCategory
                        .toLowerCase(),
              ).toList();

    return Scaffold(
      appBar: AppBar(
        backgroundColor:
            Colors.deepOrange,
        title: const Text(
          "Buy Happy",
          style: TextStyle(
            fontWeight:
                FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),

      body: loading
          ? const Center(
              child:
                  CircularProgressIndicator(),
            )
          : SingleChildScrollView(
              child: Column(
                children: [

                  Container(
                    width: double.infinity,
                    padding:
                        const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 40,
                    ),
                    decoration:
                        const BoxDecoration(
                      gradient:
                          LinearGradient(
                        colors: [
                          Color(0xFF333333),
                          Color(0xFF555555),
                        ],
                      ),
                    ),
                    child: Column(
                      children: [

                        const Text(
                          "Bem-vindo ao Buy Happy!",
                          textAlign:
                              TextAlign.center,
                          style: TextStyle(
                            fontSize: 30,
                            color:
                                Colors.white,
                            fontWeight:
                                FontWeight.bold,
                          ),
                        ),

                        const SizedBox(
                            height: 10),

                        const Text(
                          "Seu marketplace de confiança, onde economia e felicidade andam juntas!",
                          textAlign:
                              TextAlign.center,
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors
                                .white70,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(
                      height: 20),

                  SizedBox(
                    height: 50,
                    child: ListView(
                      scrollDirection:
                          Axis.horizontal,
                      padding:
                          const EdgeInsets.symmetric(
                        horizontal: 10,
                      ),
                      children: [
                        buildFilter("Todos", "Todos"),
                        buildFilter("eletronicos", "Eletrônicos"),
                        buildFilter("acessorios", "Acessórios"),
                        buildFilter("informatica", "Informática"),
                        buildFilter("esportes", "Esportes"),
                      ],
                    ),
                  ),

                  const SizedBox(
                      height: 20),

                  Padding(
                    padding:
                        const EdgeInsets.all(
                            15),
                    child:
                        GridView.builder(
                      itemCount:
                          filteredProducts
                              .length,
                      shrinkWrap: true,
                      physics:
                          const NeverScrollableScrollPhysics(),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 1,
                        childAspectRatio:
                            0.72,
                        crossAxisSpacing:
                            15,
                        mainAxisSpacing:
                            15,
                      ),
                      itemBuilder:
                          (context, index) {

                        Product product =
                            filteredProducts[
                                index];

                        return ProductCard(
                          product: product,
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget buildFilter(
    String category,
    String label,
  ) {

    bool isSelected =
        selectedCategory == category;

    return Padding(
      padding:
          const EdgeInsets.only(
              right: 10),
      child: ElevatedButton(
        style:
            ElevatedButton.styleFrom(
          backgroundColor:
              isSelected
                  ? Colors.deepOrange
                  : Colors.grey
                      .shade300,
          foregroundColor:
              isSelected
                  ? Colors.white
                  : Colors.black87,
          shape:
              RoundedRectangleBorder(
            borderRadius:
                BorderRadius.circular(
                    25),
          ),
        ),
        onPressed: () {

          setState(() {

            selectedCategory =
                category;

          });
        },
        child: Text(label),
      ),
    );
  }
}

class ProductCard
    extends StatelessWidget {

  final Product product;

  const ProductCard({
    super.key,
    required this.product,
  });

  @override
  Widget build(BuildContext context) {

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius:
            BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(
            blurRadius: 8,
            color: Colors.black12,
            offset: Offset(0, 4),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [

          Expanded(
            child: ClipRRect(
              borderRadius:
                  const BorderRadius.vertical(
                top:
                    Radius.circular(18),
              ),
              child: Image.network(
                product.image,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            ),
          ),

          Padding(
            padding:
                const EdgeInsets.all(
                    15),
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment
                      .start,
              children: [

                Text(
                  product.name,
                  style:
                      const TextStyle(
                    fontSize: 18,
                    fontWeight:
                        FontWeight
                            .bold,
                  ),
                ),

                const SizedBox(
                    height: 8),

                Text(
                  product.description,
                  style: TextStyle(
                    color: Colors
                        .grey.shade700,
                  ),
                ),

                const SizedBox(
                    height: 12),

                Row(
                  children: [

                    const Icon(
                      Icons.star,
                      color:
                          Colors.amber,
                    ),

                    const SizedBox(
                        width: 5),

                    Text(
                      "${product.rating.toStringAsFixed(1)} (${product.reviews})"
                    ),
                  ],
                ),

                const SizedBox(
                    height: 12),

                Text(
                  "R\$ ${product.price.toStringAsFixed(2)}",
                  style:
                      const TextStyle(
                    fontSize: 22,
                    color: Colors
                        .deepOrange,
                    fontWeight:
                        FontWeight
                            .bold,
                  ),
                ),

                const SizedBox(
                    height: 15),

                SizedBox(
                  width:
                      double.infinity,
                  child:
                      ElevatedButton(
                    style:
                        ElevatedButton.styleFrom(
                      backgroundColor:
                          Colors
                              .deepOrange,
                    ),
                    onPressed: () {

                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              ProductPage(
                            product:
                                product,
                          ),
                        ),
                      );
                    },
                    child: const Text(
                      "Ver Produto",
                      style:
                          TextStyle(
                        color: Colors
                            .white,
                      ),
                    ),
                  ),
                )
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ProductPage
    extends StatelessWidget {

  final Product product;

  const ProductPage({
    super.key,
    required this.product,
  });

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(
        backgroundColor:
            Colors.deepOrange,
        title: Text(
          product.name,
          style: const TextStyle(
            color: Colors.white,
          ),
        ),
      ),

      body: SingleChildScrollView(
        padding:
            const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment
                  .start,
          children: [

            ClipRRect(
              borderRadius:
                  BorderRadius.circular(
                      15),
              child: Image.network(
                product.image,
                height: 250,
                width:
                    double.infinity,
                fit: BoxFit.cover,
              ),
            ),

            const SizedBox(
                height: 20),

            Text(
              product.name,
              style: const TextStyle(
                fontSize: 28,
                fontWeight:
                    FontWeight.bold,
              ),
            ),

            const SizedBox(
                height: 10),

            Row(
              children: [

                const Icon(
                  Icons.star,
                  color:
                      Colors.amber,
                ),

                const SizedBox(
                    width: 5),

                Text(
                  "${product.rating.toStringAsFixed(1)} (${product.reviews} avaliações)"
                ),
              ],
            ),

            const SizedBox(
                height: 15),

            Text(
              "R\$ ${product.price.toStringAsFixed(2)}",
              style: const TextStyle(
                fontSize: 30,
                color:
                    Colors.deepOrange,
                fontWeight:
                    FontWeight.bold,
              ),
            ),

            const SizedBox(
                height: 20),

            Text(
              product.description,
              style:
                  const TextStyle(
                fontSize: 16,
              ),
            ),

            const SizedBox(
                height: 30),

            const Text(
              "Comentários de Clientes",
              style: TextStyle(
                fontSize: 24,
                fontWeight:
                    FontWeight.bold,
              ),
            ),

            const SizedBox(
                height: 20),

            ...product.comments.map(
              (review) => Card(
                margin:
                    const EdgeInsets.only(
                  bottom: 15,
                ),
                shape:
                    RoundedRectangleBorder(
                  borderRadius:
                      BorderRadius.circular(
                          15),
                ),
                child: Padding(
                  padding:
                      const EdgeInsets.all(
                          15),
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment
                            .start,
                    children: [

                      Row(
                        children: [

                          Text(
                            review.name,
                            style:
                                const TextStyle(
                              fontWeight:
                                  FontWeight.bold,
                            ),
                          ),

                          const Spacer(),

                          Row(
                            children:
                                List.generate(
                              review.rating,
                              (index) =>
                                  const Icon(
                                Icons.star,
                                color: Colors
                                    .amber,
                                size: 18,
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(
                          height: 10),

                      Text(
                        review.comment,
                      ),

                      const SizedBox(
                          height: 10),

                      Container(
                        padding:
                            const EdgeInsets.symmetric(
                          horizontal:
                              10,
                          vertical: 6,
                        ),
                        decoration:
                            BoxDecoration(
                          color: Colors
                              .green
                              .shade100,
                          borderRadius:
                              BorderRadius.circular(
                                  20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [

                            const Icon(
                              Icons.thumb_up,
                              size: 18,
                              color: Colors.green,
                            ),

                            const SizedBox(width: 6),

                            Text(
                              "${review.trust.toStringAsFixed(0)} votos",
                              style: TextStyle(
                                color: Colors.green.shade800,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      )
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}