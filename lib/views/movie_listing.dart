import 'package:flutter/material.dart';
import 'package:southsea_cinema/constants.dart';
import 'package:southsea_cinema/models/movie.dart';
import 'package:southsea_cinema/widgets/nav_drawer.dart';
import 'package:southsea_cinema/widgets/primary_button.dart';
import 'package:southsea_cinema/repositories/basket_repository.dart';

class MovieListing extends StatefulWidget {
  final Movie movie;

  const MovieListing({
    super.key,
    required this.movie,
  });

  @override
  State<MovieListing> createState() => _MovieListingState();
}

class _MovieListingState extends State<MovieListing> {
  int selectedQuantity = 0;
  int addedQuantity = 0;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool isDarkMode = theme.brightness == Brightness.dark;
    final Color textColor =
        isDarkMode ? cinemaFontWhite : theme.colorScheme.onSurface;
    final Color mutedTextColor =
        isDarkMode ? cinemaFontMuted : theme.colorScheme.onSurfaceVariant;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text(appTitle),
        automaticallyImplyLeading: false,
        leading: Builder(
          builder: (context) {
            return IconButton(
              icon: const Icon(Icons.menu),
              tooltip: 'Open navigation menu',
              onPressed: () {
                Scaffold.of(context).openDrawer();
              },
            );
          },
        ),
      ),
      drawer: const NavDrawer(),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final bool isNarrow = constraints.maxWidth < 900;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.movie.title,
                  style: cinemaHeaderStyle.copyWith(
                    color: textColor,
                  ),
                ),
                const SizedBox(height: 12),

                // Poster of the selected movie
                Image.asset(
                  widget.movie.posterImagePath,
                  height: 280,
                  width: 190,
                  fit: BoxFit.contain,
                ),

                const SizedBox(height: 16),
                Text(
                  widget.movie.synopsis,
                  style: TextStyle(
                    color: mutedTextColor,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Text(
                      widget.movie.ageRating,
                      style: TextStyle(
                        color: textColor,
                      ),
                    ),
                    const SizedBox(width: 20),
                    Text(
                      widget.movie.runtime,
                      style: TextStyle(
                        color: textColor,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  'Screening: ${widget.movie.screeningTime}',
                  style: TextStyle(
                    color: textColor,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Ticket: ${widget.movie.formattedPrice}',
                  style: TextStyle(
                    color: textColor,
                  ),
                ),
                const SizedBox(height: 20),
                Flex(
                  direction: isNarrow ? Axis.vertical : Axis.horizontal,
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(
                      'Tickets',
                      style: TextStyle(color: textColor),
                    ),
                    SizedBox(
                      width: isNarrow ? 0 : 12,
                      height: isNarrow ? 8 : 0,
                    ),
                    DropdownMenu<int>(
                      initialSelection: selectedQuantity,
                      dropdownMenuEntries: const [
                        DropdownMenuEntry(value: 0, label: '0'),
                        DropdownMenuEntry(value: 1, label: '1'),
                        DropdownMenuEntry(value: 2, label: '2'),
                        DropdownMenuEntry(value: 3, label: '3'),
                        DropdownMenuEntry(value: 4, label: '4'),
                        DropdownMenuEntry(value: 5, label: '5'),
                      ],
                      onSelected: (value) {
                        setState(() {
                          selectedQuantity = value ?? 0;
                        });
                      },
                    ),
                    SizedBox(
                      width: isNarrow ? 0 : 12,
                      height: isNarrow ? 8 : 0,
                    ),
                    PrimaryButton(
                      label: 'ADD TO ORDER',
                      onPressed: () {
                        basketRepository.addTickets(
                          widget.movie,
                          selectedQuantity,
                        );

                        setState(() {
                          addedQuantity = selectedQuantity;
                        });
                      },
                    ),
                    SizedBox(
                      width: isNarrow ? 0 : 12,
                      height: isNarrow ? 8 : 0,
                    ),
                    Text(
                      '$addedQuantity ticket(s) added to order',
                      style: TextStyle(
                        color: mutedTextColor,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
